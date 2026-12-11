// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::deadlines_bgb::{
    bgb_192_month_marker, is_valid_date, try_eval_bgb_deadline, BgbInput, BgbOutput, DateYMD,
};
use normvm_core::tax_transfer::{
    try_evaluate_household_2026, HouseholdInput2026, HouseholdOutput2026,
};
use normvm_core::{
    try_find_min_cost_cure, try_step, validate_einheits_kg_state, Action, EinheitsKGState,
};
use serde::{Deserialize, Serialize};
use wasm_bindgen::prelude::*;

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct StateDto {
    gf_count: i64,
    gf_cooperative: bool,
    gf_exempt_181_gmbh: bool,
    gmbh_exempt_181_kg: bool,
    kg_kommanditist_vollmacht: bool,
    notgf_active: bool,
    contract_executed: bool,
    pending_deal_cents: i64,
    total_cost_cents: i64,
}

impl From<EinheitsKGState> for StateDto {
    fn from(s: EinheitsKGState) -> Self {
        Self {
            gf_count: s.gf_count,
            gf_cooperative: s.gf_cooperative,
            gf_exempt_181_gmbh: s.gf_exempt_181_gmbh,
            gmbh_exempt_181_kg: s.gmbh_exempt_181_kg,
            kg_kommanditist_vollmacht: s.kg_kommanditist_vollmacht,
            notgf_active: s.notgf_active,
            contract_executed: s.contract_executed,
            pending_deal_cents: s.pending_deal_cents,
            total_cost_cents: s.total_cost_cents,
        }
    }
}

impl From<StateDto> for EinheitsKGState {
    fn from(d: StateDto) -> Self {
        Self {
            gf_count: d.gf_count,
            gf_cooperative: d.gf_cooperative,
            gf_exempt_181_gmbh: d.gf_exempt_181_gmbh,
            gmbh_exempt_181_kg: d.gmbh_exempt_181_kg,
            kg_kommanditist_vollmacht: d.kg_kommanditist_vollmacht,
            notgf_active: d.notgf_active,
            contract_executed: d.contract_executed,
            pending_deal_cents: d.pending_deal_cents,
            total_cost_cents: d.total_cost_cents,
        }
    }
}

#[derive(Serialize)]
struct StepOk {
    status: &'static str,
    ok: bool,
    action_id: u8,
    action_name: &'static str,
    citation: &'static str,
    state: StateDto,
}

#[derive(Serialize)]
struct StepErr {
    status: &'static str,
    ok: bool,
    action_id: u8,
    action_name: &'static str,
    error_id: u8,
    error_name: &'static str,
    citation: &'static str,
}

#[derive(Serialize)]
struct TraceOk {
    status: &'static str,
    ok: bool,
    steps_executed: usize,
    state: StateDto,
}

#[derive(Serialize)]
struct TraceErr {
    status: &'static str,
    ok: bool,
    failed_step: usize,
    action_id: u8,
    action_name: &'static str,
    error_id: u8,
    error_name: &'static str,
    citation: &'static str,
}

#[derive(Serialize)]
struct CureResponse {
    found: bool,
    actions: Vec<&'static str>,
    action_ids: Vec<u8>,
    citations: Vec<&'static str>,
    seq_len: usize,
    total_cost_cents: Option<i64>,
    final_state: Option<StateDto>,
}

#[derive(Serialize)]
struct PresetsResponse {
    fuehrungslos_deadlock: StateDto,
    single_level_181: StateDto,
    hostile_gf: StateDto,
    healthy_default: StateDto,
}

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

#[wasm_bindgen]
pub fn step_json(state_json: &str, action_id: u8) -> String {
    let dto: StateDto = match serde_json::from_str(state_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid state_json: {e}")),
    };
    let Some(action) = Action::from_id(action_id) else {
        return input_err(format!("unknown action_id: {action_id}"));
    };
    let step_res = match try_step(dto.into(), action) {
        Ok(r) => r,
        Err(e) => return input_err(e.to_string()),
    };
    match step_res {
        Ok(next) => serde_json::to_string(&StepOk {
            status: "Ok",
            ok: true,
            action_id: action.id(),
            action_name: action.name(),
            citation: action.citation(),
            state: next.into(),
        })
        .unwrap_or_else(|e| input_err(e.to_string())),
        Err(err) => serde_json::to_string(&StepErr {
            status: "Err",
            ok: false,
            action_id: action.id(),
            action_name: action.name(),
            error_id: err.id(),
            error_name: err.name(),
            citation: err.citation(),
        })
        .unwrap_or_else(|e| input_err(e.to_string())),
    }
}

#[wasm_bindgen]
pub fn run_trace_json(state_json: &str, actions_json: &str) -> String {
    let dto: StateDto = match serde_json::from_str(state_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid state_json: {e}")),
    };
    let action_ids: Vec<u8> = match serde_json::from_str(actions_json) {
        Ok(a) => a,
        Err(e) => return input_err(format!("invalid actions_json: {e}")),
    };

    let mut cur: EinheitsKGState = dto.into();
    if let Err(e) = validate_einheits_kg_state(&cur) {
        return input_err(e.to_string());
    }
    for (idx, aid) in action_ids.iter().copied().enumerate() {
        let Some(action) = Action::from_id(aid) else {
            return input_err(format!("unknown action_id {aid} at index {idx}"));
        };
        let step_res = match try_step(cur, action) {
            Ok(r) => r,
            Err(e) => return input_err(e.to_string()),
        };
        match step_res {
            Ok(next) => cur = next,
            Err(err) => {
                return serde_json::to_string(&TraceErr {
                    status: "Err",
                    ok: false,
                    failed_step: idx,
                    action_id: action.id(),
                    action_name: action.name(),
                    error_id: err.id(),
                    error_name: err.name(),
                    citation: err.citation(),
                })
                .unwrap_or_else(|e| input_err(e.to_string()));
            }
        }
    }

    serde_json::to_string(&TraceOk {
        status: "Ok",
        ok: true,
        steps_executed: action_ids.len(),
        state: cur.into(),
    })
    .unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn find_cure_json(state_json: &str, max_depth: usize) -> String {
    let dto: StateDto = match serde_json::from_str(state_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid state_json: {e}")),
    };

    let cure_opt = match try_find_min_cost_cure(dto.into(), max_depth) {
        Ok(c) => c,
        Err(e) => return input_err(e.to_string()),
    };
    let resp = match cure_opt {
        Some((seq, len, final_state)) => CureResponse {
            found: true,
            actions: seq[..len].iter().map(|a| a.name()).collect(),
            action_ids: seq[..len].iter().map(|a| a.id()).collect(),
            citations: seq[..len].iter().map(|a| a.citation()).collect(),
            seq_len: len,
            total_cost_cents: Some(final_state.total_cost_cents),
            final_state: Some(final_state.into()),
        },
        None => CureResponse {
            found: false,
            actions: Vec::new(),
            action_ids: Vec::new(),
            citations: Vec::new(),
            seq_len: 0,
            total_cost_cents: None,
            final_state: None,
        },
    };

    serde_json::to_string(&resp).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn default_presets_json() -> String {
    let presets = PresetsResponse {
        fuehrungslos_deadlock: EinheitsKGState::fuehrungslos_deadlock().into(),
        single_level_181: EinheitsKGState::single_level_181().into(),
        hostile_gf: EinheitsKGState::hostile_gf().into(),
        healthy_default: EinheitsKGState::healthy_default().into(),
    };
    serde_json::to_string(&presets).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn version() -> String {
    env!("CARGO_PKG_VERSION").to_string()
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct BgbInputDto {
    start_year: i64,
    start_month: i64,
    start_day: i64,
    add_months: i64,
    extra_half_month: bool,
    ext_months: i64,
    noncontig_months: i64,
    noncontig_years: i64,
    frist_kind: i64,
    act_kind: i64,
    holiday_mask: i64,
}

impl From<BgbInputDto> for BgbInput {
    fn from(d: BgbInputDto) -> Self {
        Self {
            start_year: d.start_year,
            start_month: d.start_month,
            start_day: d.start_day,
            add_months: d.add_months,
            extra_half_month: d.extra_half_month,
            ext_months: d.ext_months,
            noncontig_months: d.noncontig_months,
            noncontig_years: d.noncontig_years,
            frist_kind: d.frist_kind,
            act_kind: d.act_kind,
            holiday_mask: d.holiday_mask,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct BgbOutputDto {
    base_year: i64,
    base_month: i64,
    base_day: i64,
    ext_year: i64,
    ext_month: i64,
    ext_day: i64,
    final_year: i64,
    final_month: i64,
    final_day: i64,
    noncontig_days: i64,
}

impl From<BgbOutput> for BgbOutputDto {
    fn from(o: BgbOutput) -> Self {
        Self {
            base_year: o.base_year,
            base_month: o.base_month,
            base_day: o.base_day,
            ext_year: o.ext_year,
            ext_month: o.ext_month,
            ext_day: o.ext_day,
            final_year: o.final_year,
            final_month: o.final_month,
            final_day: o.final_day,
            noncontig_days: o.noncontig_days,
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
struct HouseholdOutputDto {
    zve_eur: i64,
    annual_est_eur: i64,
    monthly_est_cents: i64,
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

impl From<HouseholdOutput2026> for HouseholdOutputDto {
    fn from(o: HouseholdOutput2026) -> Self {
        Self {
            zve_eur: o.zve_eur,
            annual_est_eur: o.annual_est_eur,
            monthly_est_cents: o.monthly_est_cents,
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

#[derive(Serialize)]
struct CliffPoint {
    monthly_gross_cents: i64,
    net_disposable_cents: i64,
    monthly_est_cents: i64,
    monthly_social_sec_cents: i64,
    kindergeld_cents: i64,
    wogg_cents: i64,
    kiz_cents: i64,
    sgb2_cents: i64,
    kiz_eligible: bool,
}

#[derive(Serialize)]
struct CliffEvent {
    prev_gross_cents: i64,
    gross_cents: i64,
    prev_net_cents: i64,
    net_cents: i64,
    delta_net_cents: i64,
}

#[derive(Serialize)]
struct CliffCurveResponse {
    start_cents: i64,
    end_cents: i64,
    step_cents: i64,
    point_count: usize,
    cliff_count: usize,
    cliffs: Vec<CliffEvent>,
    points: Vec<CliffPoint>,
}

#[derive(Serialize)]
struct DateYmdResponse {
    valid: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    year: Option<i64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    month: Option<i64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    day: Option<i64>,
}

#[wasm_bindgen]
pub fn bgb_192_month_marker_json(year: i64, month: i64, marker: i64) -> String {
    let resp = match bgb_192_month_marker(year, month, marker) {
        Some(d) => DateYmdResponse {
            valid: true,
            year: Some(d.year),
            month: Some(d.month),
            day: Some(d.day),
        },
        None => DateYmdResponse {
            valid: false,
            year: None,
            month: None,
            day: None,
        },
    };
    serde_json::to_string(&resp).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn is_valid_date_json(year: i64, month: i64, day: i64) -> String {
    let valid = is_valid_date(DateYMD { year, month, day });
    serde_json::to_string(&DateYmdResponse {
        valid,
        year: None,
        month: None,
        day: None,
    })
    .unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn eval_bgb_deadline_json(input_json: &str) -> String {
    let dto: BgbInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid bgb input_json: {e}")),
    };
    let out: BgbOutputDto = match try_eval_bgb_deadline(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn eval_household_2026_json(input_json: &str) -> String {
    let dto: HouseholdInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid household input_json: {e}")),
    };
    let out: HouseholdOutputDto = match try_evaluate_household_2026(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

pub const MAX_CLIFF_SCAN_POINTS: usize = 50_000;

#[wasm_bindgen]
pub fn scan_cliff_curve_json(
    base_input_json: &str,
    start_cents: i64,
    end_cents: i64,
    step_cents: i64,
) -> String {
    if step_cents <= 0 {
        return input_err("step_cents must be > 0".to_string());
    }
    if end_cents < start_cents {
        return input_err("end_cents must be >= start_cents".to_string());
    }
    let span = (end_cents as i128 - start_cents as i128) / (step_cents as i128) + 1;
    if span > MAX_CLIFF_SCAN_POINTS as i128 {
        return input_err(format!(
            "scan point count exceeds {MAX_CLIFF_SCAN_POINTS} limit"
        ));
    }
    let dto: HouseholdInputDto = match serde_json::from_str(base_input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid base_input_json: {e}")),
    };
    let base: HouseholdInput2026 = dto.into();
    let count = span as usize;
    let mut points = Vec::with_capacity(count);
    let mut cliffs = Vec::new();
    let mut prev: Option<(i64, i64)> = None;

    let mut gross = start_cents;
    loop {
        let out = match try_evaluate_household_2026(HouseholdInput2026 {
            monthly_gross_cents: gross,
            ..base
        }) {
            Ok(o) => o,
            Err(e) => return input_err(e.to_string()),
        };
        if let Some((prev_g, prev_net)) = prev {
            if out.net_disposable_cents < prev_net {
                cliffs.push(CliffEvent {
                    prev_gross_cents: prev_g,
                    gross_cents: gross,
                    prev_net_cents: prev_net,
                    net_cents: out.net_disposable_cents,
                    delta_net_cents: out.net_disposable_cents - prev_net,
                });
            }
        }
        prev = Some((gross, out.net_disposable_cents));
        points.push(CliffPoint {
            monthly_gross_cents: gross,
            net_disposable_cents: out.net_disposable_cents,
            monthly_est_cents: out.monthly_est_cents,
            monthly_social_sec_cents: out.monthly_social_sec_cents,
            kindergeld_cents: out.kindergeld_cents,
            wogg_cents: out.wogg_cents,
            kiz_cents: out.kiz_cents,
            sgb2_cents: out.sgb2_cents,
            kiz_eligible: out.kiz_eligible,
        });
        match gross.checked_add(step_cents) {
            Some(next) if next <= end_cents => gross = next,
            _ => break,
        }
    }

    let resp = CliffCurveResponse {
        start_cents,
        end_cents,
        step_cents,
        point_count: points.len(),
        cliff_count: cliffs.len(),
        cliffs,
        points,
    };
    serde_json::to_string(&resp).unwrap_or_else(|e| input_err(e.to_string()))
}

#[derive(Debug, Clone, Deserialize)]
#[serde(deny_unknown_fields)]
struct Sgb2ReformInputDto {
    child_age_months: u64,
    beeg_15_elternzeit_active: bool,
    childcare_secured_ep: i64,
    wichtiger_grund_ep: i64,
    exceptional_hardship_31a3_ep: i64,
    employer_part_time_available_ep: i64,
    duty_breach_type: u8,
    cured_or_committed_31a1_s2: bool,
    personal_hearing_requested_31a2: bool,
    regelsatz_cents: i64,
    kdu_cents: i64,
}

#[derive(Serialize)]
struct Sgb2ReformSingleDto {
    zumutbarkeit_verdict: i64,
    elternzeit_collision: bool,
    sanction_pct: u8,
    sanction_cents: i64,
    payable_regelsatz_cents: i64,
    bridge_grant_euro_100_cents: i64,
    kdu_payable_cents: i64,
    kdu_direct_to_landlord: bool,
    vwvfg_35a_automation_allowed: bool,
    vwvfg_24_fact_elicitation_required: bool,
    missing_facts_mask: u32,
}

impl From<normvm_core::sgb2_reform_2026::Sgb2ReformOutput> for Sgb2ReformSingleDto {
    fn from(o: normvm_core::sgb2_reform_2026::Sgb2ReformOutput) -> Self {
        Self {
            zumutbarkeit_verdict: o.zumutbarkeit_verdict.to_i64(),
            elternzeit_collision: o.elternzeit_collision,
            sanction_pct: o.sanction_pct,
            sanction_cents: o.sanction_cents,
            payable_regelsatz_cents: o.payable_regelsatz_cents,
            bridge_grant_euro_100_cents: o.bridge_grant_euro_100_cents,
            kdu_payable_cents: o.kdu_payable_cents,
            kdu_direct_to_landlord: o.kdu_direct_to_landlord,
            vwvfg_35a_automation_allowed: o.vwvfg_35a_automation_allowed,
            vwvfg_24_fact_elicitation_required: o.vwvfg_24_fact_elicitation_required,
            missing_facts_mask: o.missing_facts_mask,
        }
    }
}

#[derive(Serialize)]
struct Sgb2ReformResponseDto {
    zumutbarkeit_verdict: i64,
    elternzeit_collision: bool,
    sanction_pct: u8,
    sanction_cents: i64,
    payable_regelsatz_cents: i64,
    bridge_grant_euro_100_cents: i64,
    kdu_payable_cents: i64,
    kdu_direct_to_landlord: bool,
    vwvfg_35a_automation_allowed: bool,
    vwvfg_24_fact_elicitation_required: bool,
    missing_facts_mask: u32,
    patched: Sgb2ReformSingleDto,
    sgb2_xml_sha256: &'static str,
    beeg_xml_sha256: &'static str,
}

#[wasm_bindgen]
pub fn eval_sgb2_reform_2026_json(input_json: &str) -> String {
    use normvm_core::deontic::EpistemicVal;
    use normvm_core::sgb2_reform_2026::{
        eval_sgb2_reform_2026, eval_sgb2_reform_2026_patched, Sgb2ElternzeitInput,
        BEEG_XML_SHA256, SGB2_XML_SHA256,
    };
    let d: Sgb2ReformInputDto = match serde_json::from_str(input_json) {
        Ok(v) => v,
        Err(e) => return input_err(format!("invalid Sgb2ReformInputDto JSON: {e}")),
    };
    if d.regelsatz_cents < 0 || d.kdu_cents < 0 || d.duty_breach_type > 2 {
        return input_err("invalid negative benefit cents or breach type (>2)".to_string());
    }
    let inp = Sgb2ElternzeitInput {
        child_age_months: d.child_age_months,
        beeg_15_elternzeit_active: d.beeg_15_elternzeit_active,
        childcare_secured_ep: EpistemicVal::from_i64(d.childcare_secured_ep),
        wichtiger_grund_ep: EpistemicVal::from_i64(d.wichtiger_grund_ep),
        exceptional_hardship_31a3_ep: EpistemicVal::from_i64(d.exceptional_hardship_31a3_ep),
        employer_part_time_available_ep: EpistemicVal::from_i64(d.employer_part_time_available_ep),
        duty_breach_type: d.duty_breach_type,
        cured_or_committed_31a1_s2: d.cured_or_committed_31a1_s2,
        personal_hearing_requested_31a2: d.personal_hearing_requested_31a2,
        regelsatz_cents: d.regelsatz_cents,
        kdu_cents: d.kdu_cents,
    };
    let u = eval_sgb2_reform_2026(inp);
    let p = eval_sgb2_reform_2026_patched(inp);
    let resp = Sgb2ReformResponseDto {
        zumutbarkeit_verdict: u.zumutbarkeit_verdict.to_i64(),
        elternzeit_collision: u.elternzeit_collision,
        sanction_pct: u.sanction_pct,
        sanction_cents: u.sanction_cents,
        payable_regelsatz_cents: u.payable_regelsatz_cents,
        bridge_grant_euro_100_cents: u.bridge_grant_euro_100_cents,
        kdu_payable_cents: u.kdu_payable_cents,
        kdu_direct_to_landlord: u.kdu_direct_to_landlord,
        vwvfg_35a_automation_allowed: u.vwvfg_35a_automation_allowed,
        vwvfg_24_fact_elicitation_required: u.vwvfg_24_fact_elicitation_required,
        missing_facts_mask: u.missing_facts_mask,
        patched: p.into(),
        sgb2_xml_sha256: SGB2_XML_SHA256,
        beeg_xml_sha256: BEEG_XML_SHA256,
    };
    serde_json::to_string(&resp).unwrap_or_else(|e| input_err(e.to_string()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_wasm_sgb2_reform_roundtrip() {
        let q = r#"{"child_age_months":18,"beeg_15_elternzeit_active":true,"childcare_secured_ep":3,"wichtiger_grund_ep":0,"exceptional_hardship_31a3_ep":0,"employer_part_time_available_ep":0,"duty_breach_type":1,"cured_or_committed_31a1_s2":false,"personal_hearing_requested_31a2":false,"regelsatz_cents":56300,"kdu_cents":75000}"#;
        let out: serde_json::Value = serde_json::from_str(&eval_sgb2_reform_2026_json(q)).unwrap();
        assert_eq!(out["elternzeit_collision"], true);
        assert_eq!(out["sanction_cents"], 16890);
        assert_eq!(out["patched"]["elternzeit_collision"], false);
        assert_eq!(out["patched"]["zumutbarkeit_verdict"], -1);
    }

    #[test]
    fn test_wasm_json_roundtrip() {
        let presets_str = default_presets_json();
        let presets: serde_json::Value = serde_json::from_str(&presets_str).unwrap();
        assert!(presets.get("fuehrungslos_deadlock").is_some());
        assert!(presets.get("single_level_181").is_some());
        assert!(presets.get("hostile_gf").is_some());
        assert!(presets.get("healthy_default").is_some());

        let healthy = presets["healthy_default"].to_string();
        let step_res: serde_json::Value =
            serde_json::from_str(&step_json(&healthy, 0)).unwrap();
        assert_eq!(step_res["status"], "Err");
        assert_eq!(step_res["error_id"], 0);
        assert_eq!(step_res["error_name"], "Illegal170HGB");

        let deadlock = presets["fuehrungslos_deadlock"].to_string();
        let cure_res: serde_json::Value =
            serde_json::from_str(&find_cure_json(&deadlock, 6)).unwrap();
        assert_eq!(cure_res["found"], true);
        assert_eq!(cure_res["total_cost_cents"], 300000);

        let trace_res: serde_json::Value =
            serde_json::from_str(&run_trace_json(&deadlock, "[7,6,5,3]")).unwrap();
        assert_eq!(trace_res["status"], "Ok");
        assert_eq!(trace_res["state"]["contract_executed"], true);
        assert_eq!(version(), "1.0.0");
    }

    #[test]
    fn test_wasm_b1_endpoints() {
        let bgb_in = r#"{"start_year":2026,"start_month":1,"start_day":31,"add_months":1,"extra_half_month":false,"ext_months":0,"noncontig_months":0,"noncontig_years":0,"frist_kind":0,"act_kind":0,"holiday_mask":0}"#;
        let bgb_out: serde_json::Value =
            serde_json::from_str(&eval_bgb_deadline_json(bgb_in)).unwrap();
        assert_eq!(bgb_out["base_year"], 2026);
        assert_eq!(bgb_out["base_month"], 2);
        assert_eq!(bgb_out["base_day"], 28);
        assert_eq!(bgb_out["final_month"], 3);
        assert_eq!(bgb_out["final_day"], 2);

        let m192: serde_json::Value =
            serde_json::from_str(&bgb_192_month_marker_json(2024, 2, 2)).unwrap();
        assert_eq!(m192["valid"], true);
        assert_eq!(m192["day"], 29);

        let valid_d: serde_json::Value =
            serde_json::from_str(&is_valid_date_json(2026, 2, 29)).unwrap();
        assert_eq!(valid_d["valid"], false);

        let hh_in = r#"{"monthly_gross_cents":200800,"adults":2,"children_0_5":0,"children_6_13":1,"children_14_17":0,"mietenstufe":4,"actual_cold_rent_cents":85000,"heating_cents":12000,"social_sec_bps":2050,"kiz_max_per_child_cents":29700,"parent_housing_share_bps":7700,"pays_kv":true,"pays_rv":true,"wogg_21_3_abuse_penumbra":1}"#;
        let hh_out: serde_json::Value =
            serde_json::from_str(&eval_household_2026_json(hh_in)).unwrap();
        assert_eq!(hh_out["wogg_cents"], 49800);
        assert_eq!(hh_out["kiz_cents"], 29700);
        assert_eq!(hh_out["net_disposable_cents"], 265036);
        assert_eq!(hh_out["kiz_eligible"], true);
        assert_eq!(hh_out["kiz_low_cents"], 0);
        assert_eq!(hh_out["kiz_high_cents"], 29700);
        assert_eq!(hh_out["sgb2_low_cents"], 0);
        assert_eq!(hh_out["sgb2_high_cents"], 89464);
        assert_eq!(hh_out["net_low_cents"], 265036);
        assert_eq!(hh_out["net_high_cents"], 275000);
        assert_eq!(hh_out["kiz_eligible_low"], false);
        assert_eq!(hh_out["kiz_eligible_high"], true);

        let curve: serde_json::Value =
            serde_json::from_str(&scan_cliff_curve_json(hh_in, 200_700, 200_800, 100)).unwrap();
        assert_eq!(curve["point_count"], 2);
        assert_eq!(curve["cliff_count"], 1);
        assert_eq!(curve["cliffs"][0]["delta_net_cents"], -9964);

        // Extreme boundary inputs must return structured InvalidInput errors without panicking
        let bgb_max = r#"{"start_year":9223372036854775807,"start_month":1,"start_day":1,"add_months":1,"extra_half_month":false,"ext_months":0,"noncontig_months":0,"noncontig_years":0,"frist_kind":0,"act_kind":0,"holiday_mask":0}"#;
        let bgb_err: serde_json::Value =
            serde_json::from_str(&eval_bgb_deadline_json(bgb_max)).unwrap();
        assert_eq!(bgb_err["ok"], false);
        assert_eq!(bgb_err["error_name"], "InvalidInput");

        let hh_max = r#"{"monthly_gross_cents":200000,"adults":1,"children_0_5":9223372036854775807,"children_6_13":1,"children_14_17":0,"mietenstufe":3,"actual_cold_rent_cents":60000,"heating_cents":10000,"social_sec_bps":2000,"kiz_max_per_child_cents":29700,"parent_housing_share_bps":5000,"pays_kv":true,"pays_rv":true,"wogg_21_3_abuse_penumbra":0}"#;
        let hh_err: serde_json::Value =
            serde_json::from_str(&eval_household_2026_json(hh_max)).unwrap();
        assert_eq!(hh_err["ok"], false);
        assert_eq!(hh_err["error_name"], "InvalidInput");

        let kg_max = r#"{"gf_count":9223372036854775807,"gf_cooperative":true,"gf_exempt_181_gmbh":false,"gmbh_exempt_181_kg":false,"kg_kommanditist_vollmacht":true,"notgf_active":false,"contract_executed":false,"pending_deal_cents":0,"total_cost_cents":0}"#;
        let kg_err: serde_json::Value = serde_json::from_str(&step_json(kg_max, 5)).unwrap();
        assert_eq!(kg_err["ok"], false);
        assert_eq!(kg_err["error_name"], "InvalidInput");
    }

    #[test]
    fn test_scan_cliff_curve_bounds_and_edge_cases() {
        let hh_in = r#"{"monthly_gross_cents":200800,"adults":2,"children_0_5":0,"children_6_13":1,"children_14_17":0,"mietenstufe":4,"actual_cold_rent_cents":85000,"heating_cents":12000,"social_sec_bps":2050,"kiz_max_per_child_cents":29700,"parent_housing_share_bps":7700,"pays_kv":true,"pays_rv":true,"wogg_21_3_abuse_penumbra":1}"#;

        let zero_step: serde_json::Value =
            serde_json::from_str(&scan_cliff_curve_json(hh_in, 0, 100, 0)).unwrap();
        assert_eq!(zero_step["status"], "Err");

        let neg_step: serde_json::Value =
            serde_json::from_str(&scan_cliff_curve_json(hh_in, 0, 100, -10)).unwrap();
        assert_eq!(neg_step["status"], "Err");

        let inverted: serde_json::Value =
            serde_json::from_str(&scan_cliff_curve_json(hh_in, 200, 100, 10)).unwrap();
        assert_eq!(inverted["status"], "Err");

        let overflow_span: serde_json::Value =
            serde_json::from_str(&scan_cliff_curve_json(hh_in, i64::MIN, i64::MAX, 1)).unwrap();
        assert_eq!(overflow_span["status"], "Err");

        let over_limit: serde_json::Value = serde_json::from_str(&scan_cliff_curve_json(
            hh_in,
            0,
            MAX_CLIFF_SCAN_POINTS as i64,
            1,
        ))
        .unwrap();
        assert_eq!(over_limit["status"], "Err");
        assert!(over_limit["message"]
            .as_str()
            .unwrap_or_default()
            .contains("50000"));

        let at_limit: serde_json::Value = serde_json::from_str(&scan_cliff_curve_json(
            hh_in,
            0,
            (MAX_CLIFF_SCAN_POINTS - 1) as i64,
            1,
        ))
        .unwrap();
        assert_eq!(at_limit["point_count"], MAX_CLIFF_SCAN_POINTS);
    }
}
