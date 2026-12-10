// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::cluster2_deal::{
    try_eval_corporate_deal_2026, try_scan_cluster2_phase_grid, try_synthesize_clause_rewrite_c2,
    ClauseRewriteOutput, CorporateDealInput, CorporateDealOutput, PhaseGridCellC2,
    PhaseGridRequestC2, PhaseGridResultC2,
};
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
struct CorporateDealInputDto {
    transaction_value_cents: i64,
    approval_threshold_cents: i64,
    has_internal_approval: bool,
    is_real_estate_deal: bool,
    rep_kind: i64,
    joint_co_signer_present: bool,
    self_dealing_181_present: bool,
    self_dealing_181_exempted: bool,
    einheits_kg_mode: bool,
    kommanditist_voted_approval: bool,
    counterparty_bad_faith_epistemic: i64,
    share_transfer_deal: bool,
    notarial_deed_present: bool,
    informal_earnout_side_letter: bool,
    charter_waives_notarial_or_mandatory: bool,
    umwg_kind: i64,
    vote_yes_bps: i64,
    conflicted_shares_bps: i64,
    sonderrechte_impaired: bool,
    sonderrechte_consented: bool,
    anlagegesellschaft_asset_split: bool,
    operates_business_only_transferor: bool,
    pension_obligation_claim: bool,
    spaltung_operating_unit_cents: i64,
    claim_arose_year: i64,
    claim_arose_month: i64,
    claim_arose_day: i64,
    knowledge_year: i64,
    knowledge_month: i64,
    knowledge_day: i64,
    tolling_start_days: i64,
    tolling_days_negotiation_203: i64,
    neg_end_year: i64,
    neg_end_month: i64,
    neg_end_day: i64,
    litigation_tolling_days_204: i64,
    restarted_neubeginn_212: bool,
    restarted_year: i64,
    restarted_month: i64,
    restarted_day: i64,
    action_year: i64,
    action_month: i64,
    action_day: i64,
    holiday_mask: i64,
    as_of_ymd: i64,
    epistemic_mode: i64,
    enable_layer_b: bool,
    enable_layer_c: bool,
}

impl From<CorporateDealInputDto> for CorporateDealInput {
    fn from(d: CorporateDealInputDto) -> Self {
        Self {
            transaction_value_cents: d.transaction_value_cents,
            approval_threshold_cents: d.approval_threshold_cents,
            has_internal_approval: d.has_internal_approval,
            is_real_estate_deal: d.is_real_estate_deal,
            rep_kind: d.rep_kind,
            joint_co_signer_present: d.joint_co_signer_present,
            self_dealing_181_present: d.self_dealing_181_present,
            self_dealing_181_exempted: d.self_dealing_181_exempted,
            einheits_kg_mode: d.einheits_kg_mode,
            kommanditist_voted_approval: d.kommanditist_voted_approval,
            counterparty_bad_faith_epistemic: d.counterparty_bad_faith_epistemic,
            share_transfer_deal: d.share_transfer_deal,
            notarial_deed_present: d.notarial_deed_present,
            informal_earnout_side_letter: d.informal_earnout_side_letter,
            charter_waives_notarial_or_mandatory: d.charter_waives_notarial_or_mandatory,
            umwg_kind: d.umwg_kind,
            vote_yes_bps: d.vote_yes_bps,
            conflicted_shares_bps: d.conflicted_shares_bps,
            sonderrechte_impaired: d.sonderrechte_impaired,
            sonderrechte_consented: d.sonderrechte_consented,
            anlagegesellschaft_asset_split: d.anlagegesellschaft_asset_split,
            operates_business_only_transferor: d.operates_business_only_transferor,
            pension_obligation_claim: d.pension_obligation_claim,
            spaltung_operating_unit_cents: d.spaltung_operating_unit_cents,
            claim_arose_year: d.claim_arose_year,
            claim_arose_month: d.claim_arose_month,
            claim_arose_day: d.claim_arose_day,
            knowledge_year: d.knowledge_year,
            knowledge_month: d.knowledge_month,
            knowledge_day: d.knowledge_day,
            tolling_start_days: d.tolling_start_days,
            tolling_days_negotiation_203: d.tolling_days_negotiation_203,
            neg_end_year: d.neg_end_year,
            neg_end_month: d.neg_end_month,
            neg_end_day: d.neg_end_day,
            litigation_tolling_days_204: d.litigation_tolling_days_204,
            restarted_neubeginn_212: d.restarted_neubeginn_212,
            restarted_year: d.restarted_year,
            restarted_month: d.restarted_month,
            restarted_day: d.restarted_day,
            action_year: d.action_year,
            action_month: d.action_month,
            action_day: d.action_day,
            holiday_mask: d.holiday_mask,
            as_of_ymd: d.as_of_ymd,
            epistemic_mode: d.epistemic_mode,
            enable_layer_b: d.enable_layer_b,
            enable_layer_c: d.enable_layer_c,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct CorporateDealOutputDto {
    has_base_authority: bool,
    prokura_49_2_real_estate_blocked: bool,
    bgb_181_blocked: bool,
    einheits_kg_170_blocked: bool,
    evidenz_abuse_strict: bool,
    external_power_valid: bool,
    internal_duty_forbidden: bool,
    valid_yet_forbidden_trap: bool,
    form_defect_15_3: bool,
    side_letter_defect_15_4_139: bool,
    effective_vote_bps: i64,
    effective_vote_denominator_bps: i64,
    umwg_supermajority_failed: bool,
    umwg_sonderrechte_failed: bool,
    umwg_notarial_failed: bool,
    is_rechtsgrundverweisung_125: bool,
    is_rechtsfolgenverweisung_134_3: bool,
    anlagegesellschaft_134_triggered: bool,
    umwg_liability_years: i64,
    spaltung_liability_exposure_cents: i64,
    deal_valid_strict: bool,
    pre_mopeg_regime: bool,
    charter_clause_defeated_by_statute: bool,
    prescription_base_expiry_ymd: i64,
    prescription_expiry_ymd: i64,
    prescription_margin_days: i64,
    prescription_time_barred: bool,
    ablaufhemmung_203_s2_active: bool,
    umwg_14_raw_deadline_ymd: i64,
    umwg_14_shifted_deadline_ymd: i64,
    umwg_14_bgb193_shift_days: i64,
    umwg_14_margin_days: i64,
    umwg_14_time_barred: bool,
    safe_corners_count: i64,
    power_valid_corners_count: i64,
    deal_valid_corners_count: i64,
    spaltung_liable_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_external_power_strict: bool,
    deontic_external_power_possible: bool,
    deontic_internal_forbidden_strict: bool,
    deontic_deal_invalid_strict: bool,
    deontic_spaltung_liability_strict: bool,
    horty_power_cls: i64,
    horty_form_umwg_cls: i64,
    horty_form_umwg_delta_cost: i64,
    horty_verjaehrung_cls: i64,
    missing_evidence_mask: i64,
    missing_evidence_count: i64,
}

impl From<CorporateDealOutput> for CorporateDealOutputDto {
    fn from(o: CorporateDealOutput) -> Self {
        Self {
            has_base_authority: o.has_base_authority,
            prokura_49_2_real_estate_blocked: o.prokura_49_2_real_estate_blocked,
            bgb_181_blocked: o.bgb_181_blocked,
            einheits_kg_170_blocked: o.einheits_kg_170_blocked,
            evidenz_abuse_strict: o.evidenz_abuse_strict,
            external_power_valid: o.external_power_valid,
            internal_duty_forbidden: o.internal_duty_forbidden,
            valid_yet_forbidden_trap: o.valid_yet_forbidden_trap,
            form_defect_15_3: o.form_defect_15_3,
            side_letter_defect_15_4_139: o.side_letter_defect_15_4_139,
            effective_vote_bps: o.effective_vote_bps,
            effective_vote_denominator_bps: o.effective_vote_denominator_bps,
            umwg_supermajority_failed: o.umwg_supermajority_failed,
            umwg_sonderrechte_failed: o.umwg_sonderrechte_failed,
            umwg_notarial_failed: o.umwg_notarial_failed,
            is_rechtsgrundverweisung_125: o.is_rechtsgrundverweisung_125,
            is_rechtsfolgenverweisung_134_3: o.is_rechtsfolgenverweisung_134_3,
            anlagegesellschaft_134_triggered: o.anlagegesellschaft_134_triggered,
            umwg_liability_years: o.umwg_liability_years,
            spaltung_liability_exposure_cents: o.spaltung_liability_exposure_cents,
            deal_valid_strict: o.deal_valid_strict,
            pre_mopeg_regime: o.pre_mopeg_regime,
            charter_clause_defeated_by_statute: o.charter_clause_defeated_by_statute,
            prescription_base_expiry_ymd: o.prescription_base_expiry_ymd,
            prescription_expiry_ymd: o.prescription_expiry_ymd,
            prescription_margin_days: o.prescription_margin_days,
            prescription_time_barred: o.prescription_time_barred,
            ablaufhemmung_203_s2_active: o.ablaufhemmung_203_s2_active,
            umwg_14_raw_deadline_ymd: o.umwg_14_raw_deadline_ymd,
            umwg_14_shifted_deadline_ymd: o.umwg_14_shifted_deadline_ymd,
            umwg_14_bgb193_shift_days: o.umwg_14_bgb193_shift_days,
            umwg_14_margin_days: o.umwg_14_margin_days,
            umwg_14_time_barred: o.umwg_14_time_barred,
            safe_corners_count: o.safe_corners_count,
            power_valid_corners_count: o.power_valid_corners_count,
            deal_valid_corners_count: o.deal_valid_corners_count,
            spaltung_liable_corners_count: o.spaltung_liable_corners_count,
            universally_safe_all_32_corners: o.universally_safe_all_32_corners,
            deontic_external_power_strict: o.deontic_external_power_strict,
            deontic_external_power_possible: o.deontic_external_power_possible,
            deontic_internal_forbidden_strict: o.deontic_internal_forbidden_strict,
            deontic_deal_invalid_strict: o.deontic_deal_invalid_strict,
            deontic_spaltung_liability_strict: o.deontic_spaltung_liability_strict,
            horty_power_cls: o.horty_power_cls,
            horty_form_umwg_cls: o.horty_form_umwg_cls,
            horty_form_umwg_delta_cost: o.horty_form_umwg_delta_cost,
            horty_verjaehrung_cls: o.horty_verjaehrung_cls,
            missing_evidence_mask: o.missing_evidence_mask,
            missing_evidence_count: o.missing_evidence_count,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct ClauseRewriteOutputDto {
    found: bool,
    action_mask: i64,
    total_cost_cents: i64,
    safe_corners_before: i64,
    safe_corners_after: i64,
    invalid_or_liable_corners_after: i64,
    universally_safe_after: bool,
}

impl From<ClauseRewriteOutput> for ClauseRewriteOutputDto {
    fn from(o: ClauseRewriteOutput) -> Self {
        Self {
            found: o.found,
            action_mask: o.action_mask,
            total_cost_cents: o.total_cost_cents,
            safe_corners_before: o.safe_corners_before,
            safe_corners_after: o.safe_corners_after,
            invalid_or_liable_corners_after: o.invalid_or_liable_corners_after,
            universally_safe_after: o.universally_safe_after,
        }
    }
}

const fn default_max_day_offset() -> i64 {
    30
}
const fn default_day_step() -> i64 {
    2
}
const fn default_min_vote_bps() -> i64 {
    5000
}
const fn default_max_vote_bps() -> i64 {
    10_000
}
const fn default_bps_step() -> i64 {
    500
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridRequestC2Dto {
    base_input: CorporateDealInputDto,
    #[serde(default = "default_max_day_offset")]
    max_day_offset: i64,
    #[serde(default = "default_day_step")]
    day_step: i64,
    #[serde(default = "default_min_vote_bps")]
    min_vote_bps: i64,
    #[serde(default = "default_max_vote_bps")]
    max_vote_bps: i64,
    #[serde(default = "default_bps_step")]
    bps_step: i64,
}

impl From<PhaseGridRequestC2Dto> for PhaseGridRequestC2 {
    fn from(d: PhaseGridRequestC2Dto) -> Self {
        Self {
            base_input: d.base_input.into(),
            max_day_offset: d.max_day_offset,
            day_step: d.day_step,
            min_vote_bps: d.min_vote_bps,
            max_vote_bps: d.max_vote_bps,
            bps_step: d.bps_step,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridCellC2Dto {
    day_offset: i64,
    action_ymd: i64,
    vote_yes_bps: i64,
    effective_vote_bps: i64,
    umwg_supermajority_failed: bool,
    deal_valid_strict: bool,
    prescription_time_barred: bool,
    umwg_14_time_barred: bool,
    safe_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_deal_invalid_strict: bool,
    horty_form_umwg_cls: i64,
    horty_verjaehrung_cls: i64,
}

impl From<PhaseGridCellC2> for PhaseGridCellC2Dto {
    fn from(c: PhaseGridCellC2) -> Self {
        Self {
            day_offset: c.day_offset,
            action_ymd: c.action_ymd,
            vote_yes_bps: c.vote_yes_bps,
            effective_vote_bps: c.effective_vote_bps,
            umwg_supermajority_failed: c.umwg_supermajority_failed,
            deal_valid_strict: c.deal_valid_strict,
            prescription_time_barred: c.prescription_time_barred,
            umwg_14_time_barred: c.umwg_14_time_barred,
            safe_corners_count: c.safe_corners_count,
            universally_safe_all_32_corners: c.universally_safe_all_32_corners,
            deontic_deal_invalid_strict: c.deontic_deal_invalid_strict,
            horty_form_umwg_cls: c.horty_form_umwg_cls,
            horty_verjaehrung_cls: c.horty_verjaehrung_cls,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridResultC2Dto {
    day_offsets: Vec<i64>,
    vote_bps_values: Vec<i64>,
    cells: Vec<PhaseGridCellC2Dto>,
    total_cells: i64,
    universally_safe_cells: i64,
    supermajority_failed_cells: i64,
    time_barred_cells: i64,
    cliff_supermajority_bps: i64,
    cliff_umwg_14_margin_days: i64,
    cliff_prescription_margin_days: i64,
}

impl From<PhaseGridResultC2> for PhaseGridResultC2Dto {
    fn from(r: PhaseGridResultC2) -> Self {
        Self {
            day_offsets: r.day_offsets,
            vote_bps_values: r.vote_bps_values,
            cells: r.cells.into_iter().map(Into::into).collect(),
            total_cells: r.total_cells,
            universally_safe_cells: r.universally_safe_cells,
            supermajority_failed_cells: r.supermajority_failed_cells,
            time_barred_cells: r.time_barred_cells,
            cliff_supermajority_bps: r.cliff_supermajority_bps,
            cliff_umwg_14_margin_days: r.cliff_umwg_14_margin_days,
            cliff_prescription_margin_days: r.cliff_prescription_margin_days,
        }
    }
}

const fn default_c2_01_dto() -> CorporateDealInputDto {
    CorporateDealInputDto {
        transaction_value_cents: 50_000_000,
        approval_threshold_cents: 10_000_000,
        has_internal_approval: false,
        is_real_estate_deal: false,
        rep_kind: 0,
        joint_co_signer_present: false,
        self_dealing_181_present: false,
        self_dealing_181_exempted: false,
        einheits_kg_mode: false,
        kommanditist_voted_approval: false,
        counterparty_bad_faith_epistemic: 0,
        share_transfer_deal: true,
        notarial_deed_present: true,
        informal_earnout_side_letter: false,
        charter_waives_notarial_or_mandatory: false,
        umwg_kind: 0,
        vote_yes_bps: 10_000,
        conflicted_shares_bps: 0,
        sonderrechte_impaired: false,
        sonderrechte_consented: false,
        anlagegesellschaft_asset_split: false,
        operates_business_only_transferor: false,
        pension_obligation_claim: false,
        spaltung_operating_unit_cents: 0,
        claim_arose_year: 2026,
        claim_arose_month: 5,
        claim_arose_day: 15,
        knowledge_year: 2026,
        knowledge_month: 5,
        knowledge_day: 15,
        tolling_start_days: 0,
        tolling_days_negotiation_203: 0,
        neg_end_year: 2026,
        neg_end_month: 5,
        neg_end_day: 15,
        litigation_tolling_days_204: 0,
        restarted_neubeginn_212: false,
        restarted_year: 2026,
        restarted_month: 5,
        restarted_day: 15,
        action_year: 2026,
        action_month: 6,
        action_day: 1,
        holiday_mask: 0,
        as_of_ymd: 20_261_209,
        epistemic_mode: 1,
        enable_layer_b: true,
        enable_layer_c: true,
    }
}

#[wasm_bindgen]
pub fn eval_corporate_deal_2026_json(input_json: &str) -> String {
    let dto: CorporateDealInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid CorporateDealInput JSON: {e}")),
    };
    let out: CorporateDealOutputDto = match try_eval_corporate_deal_2026(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn synthesize_clause_rewrite_c2_json(input_json: &str) -> String {
    let dto: CorporateDealInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid CorporateDealInput JSON: {e}")),
    };
    let out: ClauseRewriteOutputDto = match try_synthesize_clause_rewrite_c2(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn scan_cluster2_phase_grid_json(input_json: &str) -> String {
    let dto: PhaseGridRequestC2Dto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid PhaseGridRequestC2 JSON: {e}")),
    };
    let out: PhaseGridResultC2Dto = match try_scan_cluster2_phase_grid(dto.into()) {
        Ok(o) => o.into(),
        Err(e) => return input_err(e.to_string()),
    };
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn ping_cluster2_wasm() -> String {
    concat!(env!("CARGO_PKG_NAME"), " ", env!("CARGO_PKG_VERSION"), " ok").to_string()
}

#[wasm_bindgen]
pub fn default_c2_01_json() -> String {
    serde_json::to_string(&default_c2_01_dto()).unwrap_or_else(|e| input_err(e.to_string()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_wasm_cluster2_endpoints() {
        assert_eq!(ping_cluster2_wasm(), "normvm-wasm-cluster2 0.1.0 ok");
        let c2_01 = default_c2_01_json();
        let eval_out: serde_json::Value =
            serde_json::from_str(&eval_corporate_deal_2026_json(&c2_01)).unwrap();
        assert_eq!(eval_out["valid_yet_forbidden_trap"], true);
        assert_eq!(eval_out["power_valid_corners_count"], 32);
        assert_eq!(eval_out["safe_corners_count"], 0);
        assert_eq!(eval_out["universally_safe_all_32_corners"], false);

        let synth_out: serde_json::Value =
            serde_json::from_str(&synthesize_clause_rewrite_c2_json(&c2_01)).unwrap();
        assert_eq!(synth_out["found"], true);
        assert_eq!(synth_out["action_mask"], 2);
        assert_eq!(synth_out["total_cost_cents"], 250_000);
        assert_eq!(synth_out["safe_corners_after"], 32);

        let mut base_umwg: serde_json::Value = serde_json::from_str(&c2_01).unwrap();
        base_umwg["has_internal_approval"] = serde_json::json!(true);
        base_umwg["share_transfer_deal"] = serde_json::json!(false);
        base_umwg["umwg_kind"] = serde_json::json!(1);

        let scan_req = serde_json::json!({
            "base_input": base_umwg,
            "max_day_offset": 30,
            "day_step": 10,
            "min_vote_bps": 5000,
            "max_vote_bps": 10000,
            "bps_step": 2500
        })
        .to_string();
        let scan_out: serde_json::Value =
            serde_json::from_str(&scan_cluster2_phase_grid_json(&scan_req)).unwrap();
        assert_eq!(scan_out["total_cells"], 12);
        assert_eq!(scan_out["cliff_supermajority_bps"], 7500);
        assert_eq!(scan_out["cliff_umwg_14_margin_days"], 14);
    }
}
