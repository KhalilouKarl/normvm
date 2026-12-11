// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::cliffmap_2026::{try_eval_cliffmap_2026, CliffMap2026Input, CliffMap2026Output};
use normvm_core::erbstg_2026::{
    eval_erbstg_2026, eval_verbund_13b9, scan_erbstg_cliff_2026, ErbStGCliffEvent, ErbStGInput,
    ErbStGOutput, ErbStGScanPoint, ErbStGSweepField, Verbund13b9Input, Verbund13b9Output,
    VerbundEntityInput,
};
use normvm_core::tax_transfer::HouseholdInput2026;
use serde::{Deserialize, Serialize};
use wasm_bindgen::prelude::*;

#[derive(Serialize)]
struct InputError {
    status: &'static str,
    ok: bool,
    error_name: &'static str,
    message: String,
}

fn input_err(msg: String) -> String {
    serde_json::to_string(&InputError {
        status: "Err",
        ok: false,
        error_name: "InvalidInput",
        message: msg,
    })
    .unwrap_or_else(|_| r#"{"status":"Err","ok":false,"error_name":"InvalidInput"}"#.to_string())
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct VerbundEntityInputDto {
    share_bps: i64,
    gemeiner_wert_cents: i64,
    vw_1_to_4_non_young_cents: i64,
    junges_vw_cents: i64,
    finanzmittel_non_young_cents: i64,
    junge_fm_cents: i64,
    altersvorsorge_cents: i64,
    altersvorsorge_schulden_cents: i64,
    schulden_cents: i64,
    schulden_3y_avg_cents: i64,
}

impl VerbundEntityInputDto {
    const fn zero() -> Self {
        Self {
            share_bps: 0,
            gemeiner_wert_cents: 0,
            vw_1_to_4_non_young_cents: 0,
            junges_vw_cents: 0,
            finanzmittel_non_young_cents: 0,
            junge_fm_cents: 0,
            altersvorsorge_cents: 0,
            altersvorsorge_schulden_cents: 0,
            schulden_cents: 0,
            schulden_3y_avg_cents: 0,
        }
    }
}

impl From<VerbundEntityInputDto> for VerbundEntityInput {
    fn from(d: VerbundEntityInputDto) -> Self {
        Self {
            share_bps: d.share_bps,
            gemeiner_wert_cents: d.gemeiner_wert_cents,
            vw_1_to_4_non_young_cents: d.vw_1_to_4_non_young_cents,
            junges_vw_cents: d.junges_vw_cents,
            finanzmittel_non_young_cents: d.finanzmittel_non_young_cents,
            junge_fm_cents: d.junge_fm_cents,
            altersvorsorge_cents: d.altersvorsorge_cents,
            altersvorsorge_schulden_cents: d.altersvorsorge_schulden_cents,
            schulden_cents: d.schulden_cents,
            schulden_3y_avg_cents: d.schulden_3y_avg_cents,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct Verbund13b9InputDto {
    entities: Vec<VerbundEntityInputDto>,
    intercompany_loan_cents: i64,
    intercompany_common_share_bps: i64,
}

impl TryFrom<Verbund13b9InputDto> for Verbund13b9Input {
    type Error = String;
    fn try_from(d: Verbund13b9InputDto) -> Result<Self, String> {
        if d.entities.is_empty() || d.entities.len() > 4 {
            return Err(format!(
                "Verbund13b9Input.entities must contain 1..=4 items, got {}",
                d.entities.len()
            ));
        }
        let z = VerbundEntityInput::from(VerbundEntityInputDto::zero());
        let mut arr = [z; 4];
        for (i, item) in d.entities.into_iter().enumerate() {
            arr[i] = item.into();
        }
        Ok(Self {
            entities: arr,
            intercompany_loan_cents: d.intercompany_loan_cents,
            intercompany_common_share_bps: d.intercompany_common_share_bps,
        })
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct Verbund13b9OutputDto {
    gemeiner_wert_cents: i64,
    vw_1_to_4_non_young_cents: i64,
    junges_vw_cents: i64,
    finanzmittel_non_young_cents: i64,
    junge_fm_cents: i64,
    altersvorsorge_cents: i64,
    altersvorsorge_schulden_cents: i64,
    schulden_cents: i64,
    schulden_3y_avg_cents: i64,
    eliminated_loan_cents: i64,
}

impl From<Verbund13b9Output> for Verbund13b9OutputDto {
    fn from(o: Verbund13b9Output) -> Self {
        Self {
            gemeiner_wert_cents: o.gemeiner_wert_cents,
            vw_1_to_4_non_young_cents: o.vw_1_to_4_non_young_cents,
            junges_vw_cents: o.junges_vw_cents,
            finanzmittel_non_young_cents: o.finanzmittel_non_young_cents,
            junge_fm_cents: o.junge_fm_cents,
            altersvorsorge_cents: o.altersvorsorge_cents,
            altersvorsorge_schulden_cents: o.altersvorsorge_schulden_cents,
            schulden_cents: o.schulden_cents,
            schulden_3y_avg_cents: o.schulden_3y_avg_cents,
            eliminated_loan_cents: o.eliminated_loan_cents,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct ErbStGInputDto {
    gemeiner_wert_cents: i64,
    vw_1_to_4_non_young_cents: i64,
    junges_vw_cents: i64,
    finanzmittel_non_young_cents: i64,
    junge_fm_cents: i64,
    altersvorsorge_cents: i64,
    altersvorsorge_schulden_cents: i64,
    schulden_cents: i64,
    schulden_3y_avg_cents: i64,
    ninety_pct_mode: i64,
    hauptzweck_kleene: i64,
    optionsverschonung: bool,
    vorweg_pct_bps: i64,
    vorweg_practice_kleene: i64,
    use_28a_erlass: bool,
    steuerklasse: i64,
    personal_exemption_kind: i64,
    non_business_net_cents: i64,
    acquirer_existing_non_beg_cents: i64,
    prior_10y_beg_cents: i64,
    prior_10y_total_cents: i64,
    prior_10y_actual_tax_cents: i64,
    reform_scenario: i64,
}

impl From<ErbStGInputDto> for ErbStGInput {
    fn from(d: ErbStGInputDto) -> Self {
        Self {
            gemeiner_wert_cents: d.gemeiner_wert_cents,
            vw_1_to_4_non_young_cents: d.vw_1_to_4_non_young_cents,
            junges_vw_cents: d.junges_vw_cents,
            finanzmittel_non_young_cents: d.finanzmittel_non_young_cents,
            junge_fm_cents: d.junge_fm_cents,
            altersvorsorge_cents: d.altersvorsorge_cents,
            altersvorsorge_schulden_cents: d.altersvorsorge_schulden_cents,
            schulden_cents: d.schulden_cents,
            schulden_3y_avg_cents: d.schulden_3y_avg_cents,
            ninety_pct_mode: d.ninety_pct_mode,
            hauptzweck_kleene: d.hauptzweck_kleene,
            optionsverschonung: d.optionsverschonung,
            vorweg_pct_bps: d.vorweg_pct_bps,
            vorweg_practice_kleene: d.vorweg_practice_kleene,
            use_28a_erlass: d.use_28a_erlass,
            steuerklasse: d.steuerklasse,
            personal_exemption_kind: d.personal_exemption_kind,
            non_business_net_cents: d.non_business_net_cents,
            acquirer_existing_non_beg_cents: d.acquirer_existing_non_beg_cents,
            prior_10y_beg_cents: d.prior_10y_beg_cents,
            prior_10y_total_cents: d.prior_10y_total_cents,
            prior_10y_actual_tax_cents: d.prior_10y_actual_tax_cents,
            reform_scenario: d.reform_scenario,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct ErbStGOutputDto {
    beguenstigtes_vermoegen_cents: i64,
    beg_after_vorweg_cents: i64,
    harmful_vw_cents: i64,
    verschonung_bps: i64,
    abzugsbetrag_cents: i64,
    taxable_beg_cents: i64,
    taxable_erwerb_cents: i64,
    tarif_tax_cents: i64,
    entlastung_19a_cents: i64,
    erlass_28a_cents: i64,
    final_tax_cents: i64,
    tax_low_cents: i64,
    tax_high_cents: i64,
    beg_low_cents: i64,
    beg_high_cents: i64,
    effective_tax_rate_bps: i64,
    private_benchmark_tax_cents: i64,
    tax_privilege_delta_cents: i64,
    fails_90_test: bool,
    option_20_ok: bool,
    penumbra_active: bool,
    art3_gg_privilege_witness: bool,
    is_policy_scenario_model: bool,
}

impl From<ErbStGOutput> for ErbStGOutputDto {
    fn from(o: ErbStGOutput) -> Self {
        Self {
            beguenstigtes_vermoegen_cents: o.beguenstigtes_vermoegen_cents,
            beg_after_vorweg_cents: o.beg_after_vorweg_cents,
            harmful_vw_cents: o.harmful_vw_cents,
            verschonung_bps: o.verschonung_bps,
            abzugsbetrag_cents: o.abzugsbetrag_cents,
            taxable_beg_cents: o.taxable_beg_cents,
            taxable_erwerb_cents: o.taxable_erwerb_cents,
            tarif_tax_cents: o.tarif_tax_cents,
            entlastung_19a_cents: o.entlastung_19a_cents,
            erlass_28a_cents: o.erlass_28a_cents,
            final_tax_cents: o.final_tax_cents,
            tax_low_cents: o.tax_low_cents,
            tax_high_cents: o.tax_high_cents,
            beg_low_cents: o.beg_low_cents,
            beg_high_cents: o.beg_high_cents,
            effective_tax_rate_bps: o.effective_tax_rate_bps,
            private_benchmark_tax_cents: o.private_benchmark_tax_cents,
            tax_privilege_delta_cents: o.tax_privilege_delta_cents,
            fails_90_test: o.fails_90_test,
            option_20_ok: o.option_20_ok,
            penumbra_active: o.penumbra_active,
            art3_gg_privilege_witness: o.art3_gg_privilege_witness,
            is_policy_scenario_model: o.is_policy_scenario_model,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct HouseholdInputDto {
    monthly_gross_cents: i64,
    adults: i64,
    children_0_5: i64,
    children_6_13: i64,
    children_14_17: i64,
    mietenstufe: i64,
    actual_cold_rent_cents: i64,
    heating_cents: i64,
    social_sec_bps: i64,
    kiz_max_per_child_cents: i64,
    parent_housing_share_bps: i64,
    pays_kv: bool,
    pays_rv: bool,
    wogg_21_3_abuse_penumbra: i64,
}

impl From<HouseholdInputDto> for HouseholdInput2026 {
    fn from(d: HouseholdInputDto) -> Self {
        Self {
            monthly_gross_cents: d.monthly_gross_cents,
            adults: d.adults,
            children_0_5: d.children_0_5,
            children_6_13: d.children_6_13,
            children_14_17: d.children_14_17,
            mietenstufe: d.mietenstufe,
            actual_cold_rent_cents: d.actual_cold_rent_cents,
            heating_cents: d.heating_cents,
            social_sec_bps: d.social_sec_bps,
            kiz_max_per_child_cents: d.kiz_max_per_child_cents,
            parent_housing_share_bps: d.parent_housing_share_bps,
            pays_kv: d.pays_kv,
            pays_rv: d.pays_rv,
            wogg_21_3_abuse_penumbra: d.wogg_21_3_abuse_penumbra,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct CliffMap2026InputDto {
    household: HouseholdInputDto,
    single_parent_24b: bool,
}

impl From<CliffMap2026InputDto> for CliffMap2026Input {
    fn from(d: CliffMap2026InputDto) -> Self {
        Self {
            household: d.household.into(),
            single_parent_24b: d.single_parent_24b,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct CliffMap2026OutputDto {
    entlastung_24b_annual_cents: i64,
    zve_eur: i64,
    annual_est_eur: i64,
    monthly_est_cents: i64,
    solz_threshold_cents: i64,
    annual_solz_cents: i64,
    monthly_solz_cents: i64,
    solz_in_milderungszone: bool,
    monthly_social_sec_cents: i64,
    kindergeld_cents: i64,
    sgb2_freibetrag_cents: i64,
    sgb2_countable_cents: i64,
    wogg_eligible_rent_cents: i64,
    wogg_countable_cents: i64,
    wogg_low_cents: i64,
    wogg_high_cents: i64,
    wogg_cents: i64,
    kiz_cents: i64,
    sgb2_cents: i64,
    net_disposable_cents: i64,
    kiz_eligible: bool,
    kiz_low_cents: i64,
    kiz_high_cents: i64,
    sgb2_low_cents: i64,
    sgb2_high_cents: i64,
    net_low_cents: i64,
    net_high_cents: i64,
    kiz_eligible_low: bool,
    kiz_eligible_high: bool,
}

impl From<CliffMap2026Output> for CliffMap2026OutputDto {
    fn from(o: CliffMap2026Output) -> Self {
        Self {
            entlastung_24b_annual_cents: o.entlastung_24b_annual_cents,
            zve_eur: o.zve_eur,
            annual_est_eur: o.annual_est_eur,
            monthly_est_cents: o.monthly_est_cents,
            solz_threshold_cents: o.solz_threshold_cents,
            annual_solz_cents: o.annual_solz_cents,
            monthly_solz_cents: o.monthly_solz_cents,
            solz_in_milderungszone: o.solz_in_milderungszone,
            monthly_social_sec_cents: o.monthly_social_sec_cents,
            kindergeld_cents: o.kindergeld_cents,
            sgb2_freibetrag_cents: o.sgb2_freibetrag_cents,
            sgb2_countable_cents: o.sgb2_countable_cents,
            wogg_eligible_rent_cents: o.wogg_eligible_rent_cents,
            wogg_countable_cents: o.wogg_countable_cents,
            wogg_low_cents: o.wogg_low_cents,
            wogg_high_cents: o.wogg_high_cents,
            wogg_cents: o.wogg_cents,
            kiz_cents: o.kiz_cents,
            sgb2_cents: o.sgb2_cents,
            net_disposable_cents: o.net_disposable_cents,
            kiz_eligible: o.kiz_eligible,
            kiz_low_cents: o.kiz_low_cents,
            kiz_high_cents: o.kiz_high_cents,
            sgb2_low_cents: o.sgb2_low_cents,
            sgb2_high_cents: o.sgb2_high_cents,
            net_low_cents: o.net_low_cents,
            net_high_cents: o.net_high_cents,
            kiz_eligible_low: o.kiz_eligible_low,
            kiz_eligible_high: o.kiz_eligible_high,
        }
    }
}

#[derive(Debug, Clone, Deserialize)]
struct ErbStGCliffScanInputDto {
    base_input: ErbStGInputDto,
    sweep_field: String,
    start_cents: i64,
    step_cents: i64,
    steps: usize,
}

#[derive(Debug, Clone, Serialize)]
struct ErbStGScanPointDto {
    param_cents: i64,
    beguenstigtes_vermoegen_cents: i64,
    verschonung_bps: i64,
    final_tax_cents: i64,
    effective_tax_rate_bps: i64,
    fails_90_test: bool,
    option_20_ok: bool,
}

impl From<ErbStGScanPoint> for ErbStGScanPointDto {
    fn from(p: ErbStGScanPoint) -> Self {
        Self {
            param_cents: p.param_cents,
            beguenstigtes_vermoegen_cents: p.beguenstigtes_vermoegen_cents,
            verschonung_bps: p.verschonung_bps,
            final_tax_cents: p.final_tax_cents,
            effective_tax_rate_bps: p.effective_tax_rate_bps,
            fails_90_test: p.fails_90_test,
            option_20_ok: p.option_20_ok,
        }
    }
}

#[derive(Debug, Clone, Serialize)]
struct ErbStGCliffEventDto {
    prev_param_cents: i64,
    param_cents: i64,
    prev_tax_cents: i64,
    tax_cents: i64,
    delta_tax_cents: i64,
    step_cents: i64,
    marginal_rate_bps: i64,
}

impl From<ErbStGCliffEvent> for ErbStGCliffEventDto {
    fn from(c: ErbStGCliffEvent) -> Self {
        Self {
            prev_param_cents: c.prev_param_cents,
            param_cents: c.param_cents,
            prev_tax_cents: c.prev_tax_cents,
            tax_cents: c.tax_cents,
            delta_tax_cents: c.delta_tax_cents,
            step_cents: c.step_cents,
            marginal_rate_bps: c.marginal_rate_bps,
        }
    }
}

#[derive(Debug, Clone, Serialize)]
struct ErbStGCliffScanResponseDto {
    sweep_field: String,
    start_cents: i64,
    step_cents: i64,
    point_count: usize,
    cliff_count: usize,
    cliffs: Vec<ErbStGCliffEventDto>,
    points: Vec<ErbStGScanPointDto>,
}

#[derive(Serialize)]
struct PresetsB2Response {
    erbstg_mittelstand_10m: ErbStGInputDto,
    erbstg_90m_cliff_pre: ErbStGInputDto,
    erbstg_90m_cliff_post: ErbStGInputDto,
    erbstg_bfh_49_21_penumbra: ErbStGInputDto,
    erbstg_28a_billionaire: ErbStGInputDto,
    erbstg_karlsruhe_model1_spd: ErbStGInputDto,
    erbstg_karlsruhe_model2_flat10: ErbStGInputDto,
    erbstg_karlsruhe_model3_cap26m: ErbStGInputDto,
    verbund_3_entities: Verbund13b9InputDto,
    cliffmap_solz_milderung: CliffMap2026InputDto,
    cliffmap_24b_single_parent: CliffMap2026InputDto,
}

const fn base_erbstg_dto() -> ErbStGInputDto {
    ErbStGInputDto {
        gemeiner_wert_cents: 1_000_000_000,
        vw_1_to_4_non_young_cents: 0,
        junges_vw_cents: 0,
        finanzmittel_non_young_cents: 0,
        junge_fm_cents: 0,
        altersvorsorge_cents: 0,
        altersvorsorge_schulden_cents: 0,
        schulden_cents: 0,
        schulden_3y_avg_cents: 0,
        ninety_pct_mode: 0,
        hauptzweck_kleene: 0,
        optionsverschonung: false,
        vorweg_pct_bps: 0,
        vorweg_practice_kleene: 0,
        use_28a_erlass: false,
        steuerklasse: 1,
        personal_exemption_kind: 1,
        non_business_net_cents: 0,
        acquirer_existing_non_beg_cents: 0,
        prior_10y_beg_cents: 0,
        prior_10y_total_cents: 0,
        prior_10y_actual_tax_cents: 0,
        reform_scenario: 0,
    }
}

#[wasm_bindgen]
pub fn eval_erbstg_2026_json(input_json: &str) -> String {
    let dto: ErbStGInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid ErbStGInput JSON: {e}")),
    };
    let out: ErbStGOutputDto = eval_erbstg_2026(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn eval_verbund_13b9_json(input_json: &str) -> String {
    let dto: Verbund13b9InputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid Verbund13b9Input JSON: {e}")),
    };
    let core_in: Verbund13b9Input = match dto.try_into() {
        Ok(v) => v,
        Err(msg) => return input_err(msg),
    };
    let out: Verbund13b9OutputDto = eval_verbund_13b9(core_in).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn eval_cliffmap_2026_json(input_json: &str) -> String {
    let dto: CliffMap2026InputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid CliffMap2026Input JSON: {e}")),
    };
    let out: CliffMap2026OutputDto = match try_eval_cliffmap_2026(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn scan_erbstg_cliff_2026_json(input_json: &str) -> String {
    let dto: ErbStGCliffScanInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid ErbStGCliffScanInput JSON: {e}")),
    };
    let field = match dto.sweep_field.as_str() {
        "gemeiner_wert_cents" => ErbStGSweepField::GemeinerWertCents,
        "finanzmittel_non_young_cents" => ErbStGSweepField::FinanzmittelNonYoungCents,
        "vw_1_to_4_non_young_cents" => ErbStGSweepField::Vw1To4NonYoungCents,
        other => return input_err(format!("unsupported sweep_field '{other}'")),
    };
    if dto.start_cents < 0 {
        return input_err("start_cents must be >= 0".to_string());
    }
    if dto.step_cents < 1 {
        return input_err("step_cents must be >= 1".to_string());
    }
    if dto.steps < 2 || dto.steps > 1000 {
        return input_err("steps must be in 2..=1000".to_string());
    }

    let zero_pt = ErbStGScanPoint {
        param_cents: 0,
        beguenstigtes_vermoegen_cents: 0,
        verschonung_bps: 0,
        final_tax_cents: 0,
        effective_tax_rate_bps: 0,
        fails_90_test: false,
        option_20_ok: false,
    };
    let zero_cl = ErbStGCliffEvent {
        prev_param_cents: 0,
        param_cents: 0,
        prev_tax_cents: 0,
        tax_cents: 0,
        delta_tax_cents: 0,
        step_cents: 0,
        marginal_rate_bps: 0,
    };
    let mut pt_buf = vec![zero_pt; dto.steps];
    let mut cl_buf = vec![zero_cl; dto.steps];
    let (pt_n, cl_n) = scan_erbstg_cliff_2026(
        dto.base_input.into(),
        field,
        dto.start_cents,
        dto.step_cents,
        dto.steps,
        &mut pt_buf,
        &mut cl_buf,
    );

    let resp = ErbStGCliffScanResponseDto {
        sweep_field: dto.sweep_field,
        start_cents: dto.start_cents,
        step_cents: dto.step_cents,
        point_count: pt_n,
        cliff_count: cl_n,
        cliffs: cl_buf[..cl_n].iter().copied().map(Into::into).collect(),
        points: pt_buf[..pt_n].iter().copied().map(Into::into).collect(),
    };
    serde_json::to_string(&resp).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn default_presets_b2_json() -> String {
    let presets = PresetsB2Response {
        erbstg_mittelstand_10m: base_erbstg_dto(),
        erbstg_90m_cliff_pre: ErbStGInputDto {
            gemeiner_wert_cents: 8_999_999_900,
            optionsverschonung: true,
            ..base_erbstg_dto()
        },
        erbstg_90m_cliff_post: ErbStGInputDto {
            gemeiner_wert_cents: 9_000_000_000,
            optionsverschonung: true,
            ..base_erbstg_dto()
        },
        erbstg_bfh_49_21_penumbra: ErbStGInputDto {
            gemeiner_wert_cents: 2_000_000_000,
            finanzmittel_non_young_cents: 1_800_000_000,
            schulden_cents: 1_400_000_000,
            ninety_pct_mode: 1,
            hauptzweck_kleene: 1,
            optionsverschonung: true,
            non_business_net_cents: 640_000_000,
            ..base_erbstg_dto()
        },
        erbstg_28a_billionaire: ErbStGInputDto {
            gemeiner_wert_cents: 10_000_000_000,
            use_28a_erlass: true,
            ..base_erbstg_dto()
        },
        erbstg_karlsruhe_model1_spd: ErbStGInputDto {
            gemeiner_wert_cents: 10_000_000_000,
            optionsverschonung: true,
            reform_scenario: 1,
            ..base_erbstg_dto()
        },
        erbstg_karlsruhe_model2_flat10: ErbStGInputDto {
            gemeiner_wert_cents: 10_000_000_000,
            optionsverschonung: true,
            reform_scenario: 2,
            ..base_erbstg_dto()
        },
        erbstg_karlsruhe_model3_cap26m: ErbStGInputDto {
            gemeiner_wert_cents: 10_000_000_000,
            optionsverschonung: true,
            reform_scenario: 3,
            ..base_erbstg_dto()
        },
        verbund_3_entities: Verbund13b9InputDto {
            entities: vec![
                VerbundEntityInputDto {
                    share_bps: 10_000,
                    gemeiner_wert_cents: 1_000_000_000,
                    vw_1_to_4_non_young_cents: 50_000_000,
                    finanzmittel_non_young_cents: 300_000_000,
                    schulden_cents: 100_000_000,
                    schulden_3y_avg_cents: 120_000_000,
                    ..VerbundEntityInputDto::zero()
                },
                VerbundEntityInputDto {
                    share_bps: 10_000,
                    gemeiner_wert_cents: 2_000_000_000,
                    vw_1_to_4_non_young_cents: 100_000_000,
                    junges_vw_cents: 40_000_000,
                    finanzmittel_non_young_cents: 250_000_000,
                    schulden_cents: 250_000_000,
                    schulden_3y_avg_cents: 260_000_000,
                    ..VerbundEntityInputDto::zero()
                },
                VerbundEntityInputDto {
                    share_bps: 5_000,
                    gemeiner_wert_cents: 1_000_000_000,
                    vw_1_to_4_non_young_cents: 80_000_000,
                    finanzmittel_non_young_cents: 200_000_000,
                    junge_fm_cents: 20_000_000,
                    altersvorsorge_cents: 60_000_000,
                    altersvorsorge_schulden_cents: 60_000_000,
                    schulden_cents: 100_000_000,
                    schulden_3y_avg_cents: 100_000_000,
                    ..VerbundEntityInputDto::zero()
                },
            ],
            intercompany_loan_cents: 200_000_000,
            intercompany_common_share_bps: 10_000,
        },
        cliffmap_solz_milderung: CliffMap2026InputDto {
            household: HouseholdInputDto {
                monthly_gross_cents: 798_800,
                adults: 1,
                children_0_5: 0,
                children_6_13: 0,
                children_14_17: 0,
                mietenstufe: 4,
                actual_cold_rent_cents: 70_000,
                heating_cents: 10_000,
                social_sec_bps: 2_050,
                kiz_max_per_child_cents: 29_700,
                parent_housing_share_bps: 7_700,
                pays_kv: true,
                pays_rv: true,
                wogg_21_3_abuse_penumbra: 0,
            },
            single_parent_24b: false,
        },
        cliffmap_24b_single_parent: CliffMap2026InputDto {
            household: HouseholdInputDto {
                monthly_gross_cents: 142_500,
                adults: 1,
                children_0_5: 0,
                children_6_13: 1,
                children_14_17: 0,
                mietenstufe: 4,
                actual_cold_rent_cents: 70_000,
                heating_cents: 10_000,
                social_sec_bps: 2_050,
                kiz_max_per_child_cents: 29_700,
                parent_housing_share_bps: 7_700,
                pays_kv: true,
                pays_rv: true,
                wogg_21_3_abuse_penumbra: 0,
            },
            single_parent_24b: true,
        },
    };
    serde_json::to_string(&presets).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn version() -> String {
    env!("CARGO_PKG_VERSION").to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_wasm_b2_endpoints_and_presets() {
        let presets_str = default_presets_b2_json();
        let presets: serde_json::Value = serde_json::from_str(&presets_str).unwrap();
        assert_eq!(version(), "1.0.0");

        let pre = presets["erbstg_90m_cliff_pre"].to_string();
        let pre_out: serde_json::Value =
            serde_json::from_str(&eval_erbstg_2026_json(&pre)).unwrap();
        assert_eq!(pre_out["verschonung_bps"], 1500);
        assert_eq!(pre_out["final_tax_cents"], 2_282_997_000i64);

        let post = presets["erbstg_90m_cliff_post"].to_string();
        let post_out: serde_json::Value =
            serde_json::from_str(&eval_erbstg_2026_json(&post)).unwrap();
        assert_eq!(post_out["verschonung_bps"], 0);
        assert_eq!(post_out["final_tax_cents"], 2_688_000_000i64);

        let pen = presets["erbstg_bfh_49_21_penumbra"].to_string();
        let pen_out: serde_json::Value =
            serde_json::from_str(&eval_erbstg_2026_json(&pen)).unwrap();
        assert_eq!(pen_out["penumbra_active"], true);
        assert_eq!(pen_out["tax_low_cents"], 114_000_000);
        assert_eq!(pen_out["tax_high_cents"], 702_000_000);

        let verbund = presets["verbund_3_entities"].to_string();
        let verbund_out: serde_json::Value =
            serde_json::from_str(&eval_verbund_13b9_json(&verbund)).unwrap();
        assert_eq!(verbund_out["gemeiner_wert_cents"], 3_500_000_000i64);
        assert_eq!(verbund_out["eliminated_loan_cents"], 200_000_000);

        let cm = presets["cliffmap_24b_single_parent"].to_string();
        let cm_out: serde_json::Value =
            serde_json::from_str(&eval_cliffmap_2026_json(&cm)).unwrap();
        assert_eq!(cm_out["entlastung_24b_annual_cents"], 426_000);
        assert_eq!(cm_out["net_disposable_cents"], 217_588);

        let scan_in = serde_json::json!({
            "base_input": presets["erbstg_90m_cliff_pre"],
            "sweep_field": "gemeiner_wert_cents",
            "start_cents": 8_999_999_900i64,
            "step_cents": 100,
            "steps": 3
        })
        .to_string();
        let scan_out: serde_json::Value =
            serde_json::from_str(&scan_erbstg_cliff_2026_json(&scan_in)).unwrap();
        assert_eq!(scan_out["point_count"], 3);
        assert_eq!(scan_out["cliff_count"], 1);
        assert_eq!(scan_out["cliffs"][0]["delta_tax_cents"], 405_003_000i64);
    }
}
