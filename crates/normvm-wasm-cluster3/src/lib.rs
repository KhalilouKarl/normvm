// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use normvm_core::cluster3_eu_reg::{
    eval_eu_de_regulatory_2026, scan_cluster3_phase_grid, synthesize_compliance_repair_c3,
    ComplianceRepairOutput, EuDeRegulatoryInput, EuDeRegulatoryOutput, PhaseGridCellC3,
    PhaseGridRequestC3, PhaseGridResultC3,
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
struct EuDeRegulatoryInputDto {
    is_financial_entity_dora: bool,
    is_important_nis2_entity: bool,
    is_aml_obligated_gwg: bool,
    is_public_authority_land: bool,
    holiday_mask: i64,
    employee_count: i64,
    gdpr_art6_basis_present: bool,
    relies_on_bdsg_26_or_ldsg_without_art88_2: bool,
    art88_2_safeguards_documented: bool,
    special_category_data_art9: bool,
    bdsg_22_safeguards: bool,
    automated_decision_art22_impact: bool,
    human_review_substantive_epistemic: i64,
    cross_border_non_eea: bool,
    transfer_supplementary_measures_epistemic: i64,
    ai_prohibited_art5_manipulation_or_social_score: bool,
    ai_annex3_high_risk: bool,
    ai_fraud_or_aml_exemption_5b: bool,
    ai_profiling_natural_persons: bool,
    art6_3_narrow_derogation_claimed: bool,
    ai_gpai_model: bool,
    ai_risk_mgmt_fria_present: bool,
    ai_human_oversight_present: bool,
    cyber_incident_occurred: bool,
    incident_hours_since_detection: i64,
    incident_hours_since_classification: i64,
    dora_4h_initial_notified: bool,
    bsig_24h_early_notified: bool,
    gdpr_72h_notified: bool,
    is_cross_border_nis2_dora: bool,
    incident_year: i64,
    incident_month: i64,
    incident_day: i64,
    final_report_year: i64,
    final_report_month: i64,
    final_report_day: i64,
    aml_sar_filed_gwg_43: bool,
    data_subject_access_req_art15: bool,
    gwg_8_4_retention_active: bool,
    retention_years_elapsed: i64,
    deletion_requested_art17: bool,
    vendor_sla_waives_audit_or_subcontracting_unrestricted: bool,
    gold_plating_contested: bool,
    dpo_appointed_bdsg_38: bool,
    as_of_ymd: i64,
    epistemic_mode: i64,
    enable_layer_b: bool,
    enable_layer_c: bool,
}

impl From<EuDeRegulatoryInputDto> for EuDeRegulatoryInput {
    fn from(d: EuDeRegulatoryInputDto) -> Self {
        Self {
            is_financial_entity_dora: d.is_financial_entity_dora,
            is_important_nis2_entity: d.is_important_nis2_entity,
            is_aml_obligated_gwg: d.is_aml_obligated_gwg,
            is_public_authority_land: d.is_public_authority_land,
            holiday_mask: d.holiday_mask,
            employee_count: d.employee_count,
            gdpr_art6_basis_present: d.gdpr_art6_basis_present,
            relies_on_bdsg_26_or_ldsg_without_art88_2: d.relies_on_bdsg_26_or_ldsg_without_art88_2,
            art88_2_safeguards_documented: d.art88_2_safeguards_documented,
            special_category_data_art9: d.special_category_data_art9,
            bdsg_22_safeguards: d.bdsg_22_safeguards,
            automated_decision_art22_impact: d.automated_decision_art22_impact,
            human_review_substantive_epistemic: d.human_review_substantive_epistemic,
            cross_border_non_eea: d.cross_border_non_eea,
            transfer_supplementary_measures_epistemic: d.transfer_supplementary_measures_epistemic,
            ai_prohibited_art5_manipulation_or_social_score: d
                .ai_prohibited_art5_manipulation_or_social_score,
            ai_annex3_high_risk: d.ai_annex3_high_risk,
            ai_fraud_or_aml_exemption_5b: d.ai_fraud_or_aml_exemption_5b,
            ai_profiling_natural_persons: d.ai_profiling_natural_persons,
            art6_3_narrow_derogation_claimed: d.art6_3_narrow_derogation_claimed,
            ai_gpai_model: d.ai_gpai_model,
            ai_risk_mgmt_fria_present: d.ai_risk_mgmt_fria_present,
            ai_human_oversight_present: d.ai_human_oversight_present,
            cyber_incident_occurred: d.cyber_incident_occurred,
            incident_hours_since_detection: d.incident_hours_since_detection,
            incident_hours_since_classification: d.incident_hours_since_classification,
            dora_4h_initial_notified: d.dora_4h_initial_notified,
            bsig_24h_early_notified: d.bsig_24h_early_notified,
            gdpr_72h_notified: d.gdpr_72h_notified,
            is_cross_border_nis2_dora: d.is_cross_border_nis2_dora,
            incident_year: d.incident_year,
            incident_month: d.incident_month,
            incident_day: d.incident_day,
            final_report_year: d.final_report_year,
            final_report_month: d.final_report_month,
            final_report_day: d.final_report_day,
            aml_sar_filed_gwg_43: d.aml_sar_filed_gwg_43,
            data_subject_access_req_art15: d.data_subject_access_req_art15,
            gwg_8_4_retention_active: d.gwg_8_4_retention_active,
            retention_years_elapsed: d.retention_years_elapsed,
            deletion_requested_art17: d.deletion_requested_art17,
            vendor_sla_waives_audit_or_subcontracting_unrestricted: d
                .vendor_sla_waives_audit_or_subcontracting_unrestricted,
            gold_plating_contested: d.gold_plating_contested,
            dpo_appointed_bdsg_38: d.dpo_appointed_bdsg_38,
            as_of_ymd: d.as_of_ymd,
            epistemic_mode: d.epistemic_mode,
            enable_layer_b: d.enable_layer_b,
            enable_layer_c: d.enable_layer_c,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct EuDeRegulatoryOutputDto {
    gdpr_art6_missing: bool,
    eu_c34_21_bdsg26_ldsg_invalid: bool,
    special_category_art9_violation: bool,
    art22_schufa_violation_strict: bool,
    schrems2_transfer_violation_strict: bool,
    bdsg_38_dpo_required: bool,
    dpo_violation_strict: bool,
    ai_act_art5_in_force: bool,
    ai_act_gpai_in_force: bool,
    ai_act_annex3_in_force: bool,
    ai_act_annex1_in_force: bool,
    ai_art5_prohibited_triggered: bool,
    ai_annex3_high_risk_effective: bool,
    ai_art6_3_derogation_barred_profiling: bool,
    ai_annex3_violation_strict: bool,
    ai_gpai_violation_strict: bool,
    dora_lex_specialis_displaces_nis2: bool,
    dora_4h_missed_strict: bool,
    bsig_24h_missed_strict: bool,
    gdpr_72h_missed_strict: bool,
    bsig_final_report_1m_raw_ymd: i64,
    bsig_final_report_1m_shifted_ymd: i64,
    bsig_final_report_bgb193_shift_days: i64,
    bsig_final_report_margin_days: i64,
    bsig_final_report_time_barred: bool,
    sar_art15_gwg47_conflict_active: bool,
    gdpr_art17_retention_shielded: bool,
    gdpr_art17_retention_violation_strict: bool,
    sla_clause_defeated_by_statute: bool,
    lex_superior_eu_overrides_national: bool,
    strict_compliant: bool,
    safe_corners_count: i64,
    gdpr_compliant_corners_count: i64,
    ai_compliant_corners_count: i64,
    incident_compliant_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_gdpr_processing_forbidden_strict: bool,
    deontic_ai_deployment_forbidden_strict: bool,
    deontic_incident_breach_strict: bool,
    deontic_sar_double_bind_possible: bool,
    deontic_sla_clause_defeated: bool,
    horty_gdpr_schufa_schrems_cls: i64,
    horty_gdpr_schufa_schrems_delta_cost: i64,
    horty_ai_act_cls: i64,
    horty_dora_nis2_aml_cls: i64,
    missing_evidence_mask: i64,
    missing_evidence_count: i64,
}

impl From<EuDeRegulatoryOutput> for EuDeRegulatoryOutputDto {
    fn from(o: EuDeRegulatoryOutput) -> Self {
        Self {
            gdpr_art6_missing: o.gdpr_art6_missing,
            eu_c34_21_bdsg26_ldsg_invalid: o.eu_c34_21_bdsg26_ldsg_invalid,
            special_category_art9_violation: o.special_category_art9_violation,
            art22_schufa_violation_strict: o.art22_schufa_violation_strict,
            schrems2_transfer_violation_strict: o.schrems2_transfer_violation_strict,
            bdsg_38_dpo_required: o.bdsg_38_dpo_required,
            dpo_violation_strict: o.dpo_violation_strict,
            ai_act_art5_in_force: o.ai_act_art5_in_force,
            ai_act_gpai_in_force: o.ai_act_gpai_in_force,
            ai_act_annex3_in_force: o.ai_act_annex3_in_force,
            ai_act_annex1_in_force: o.ai_act_annex1_in_force,
            ai_art5_prohibited_triggered: o.ai_art5_prohibited_triggered,
            ai_annex3_high_risk_effective: o.ai_annex3_high_risk_effective,
            ai_art6_3_derogation_barred_profiling: o.ai_art6_3_derogation_barred_profiling,
            ai_annex3_violation_strict: o.ai_annex3_violation_strict,
            ai_gpai_violation_strict: o.ai_gpai_violation_strict,
            dora_lex_specialis_displaces_nis2: o.dora_lex_specialis_displaces_nis2,
            dora_4h_missed_strict: o.dora_4h_missed_strict,
            bsig_24h_missed_strict: o.bsig_24h_missed_strict,
            gdpr_72h_missed_strict: o.gdpr_72h_missed_strict,
            bsig_final_report_1m_raw_ymd: o.bsig_final_report_1m_raw_ymd,
            bsig_final_report_1m_shifted_ymd: o.bsig_final_report_1m_shifted_ymd,
            bsig_final_report_bgb193_shift_days: o.bsig_final_report_bgb193_shift_days,
            bsig_final_report_margin_days: o.bsig_final_report_margin_days,
            bsig_final_report_time_barred: o.bsig_final_report_time_barred,
            sar_art15_gwg47_conflict_active: o.sar_art15_gwg47_conflict_active,
            gdpr_art17_retention_shielded: o.gdpr_art17_retention_shielded,
            gdpr_art17_retention_violation_strict: o.gdpr_art17_retention_violation_strict,
            sla_clause_defeated_by_statute: o.sla_clause_defeated_by_statute,
            lex_superior_eu_overrides_national: o.lex_superior_eu_overrides_national,
            strict_compliant: o.strict_compliant,
            safe_corners_count: o.safe_corners_count,
            gdpr_compliant_corners_count: o.gdpr_compliant_corners_count,
            ai_compliant_corners_count: o.ai_compliant_corners_count,
            incident_compliant_corners_count: o.incident_compliant_corners_count,
            universally_safe_all_32_corners: o.universally_safe_all_32_corners,
            deontic_gdpr_processing_forbidden_strict: o.deontic_gdpr_processing_forbidden_strict,
            deontic_ai_deployment_forbidden_strict: o.deontic_ai_deployment_forbidden_strict,
            deontic_incident_breach_strict: o.deontic_incident_breach_strict,
            deontic_sar_double_bind_possible: o.deontic_sar_double_bind_possible,
            deontic_sla_clause_defeated: o.deontic_sla_clause_defeated,
            horty_gdpr_schufa_schrems_cls: o.horty_gdpr_schufa_schrems_cls,
            horty_gdpr_schufa_schrems_delta_cost: o.horty_gdpr_schufa_schrems_delta_cost,
            horty_ai_act_cls: o.horty_ai_act_cls,
            horty_dora_nis2_aml_cls: o.horty_dora_nis2_aml_cls,
            missing_evidence_mask: o.missing_evidence_mask,
            missing_evidence_count: o.missing_evidence_count,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct ComplianceRepairOutputDto {
    found: bool,
    action_mask: i64,
    total_cost_cents: i64,
    safe_corners_before: i64,
    safe_corners_after: i64,
    non_compliant_corners_after: i64,
    universally_safe_after: bool,
}

impl From<ComplianceRepairOutput> for ComplianceRepairOutputDto {
    fn from(o: ComplianceRepairOutput) -> Self {
        Self {
            found: o.found,
            action_mask: o.action_mask,
            total_cost_cents: o.total_cost_cents,
            safe_corners_before: o.safe_corners_before,
            safe_corners_after: o.safe_corners_after,
            non_compliant_corners_after: o.non_compliant_corners_after,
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
const fn default_min_employees() -> i64 {
    15
}
const fn default_max_employees() -> i64 {
    25
}
const fn default_employee_step() -> i64 {
    1
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridRequestC3Dto {
    base_input: EuDeRegulatoryInputDto,
    #[serde(default = "default_max_day_offset")]
    max_day_offset: i64,
    #[serde(default = "default_day_step")]
    day_step: i64,
    #[serde(default = "default_min_employees")]
    min_employees: i64,
    #[serde(default = "default_max_employees")]
    max_employees: i64,
    #[serde(default = "default_employee_step")]
    employee_step: i64,
}

impl From<PhaseGridRequestC3Dto> for PhaseGridRequestC3 {
    fn from(d: PhaseGridRequestC3Dto) -> Self {
        Self {
            base_input: d.base_input.into(),
            max_day_offset: d.max_day_offset,
            day_step: d.day_step,
            min_employees: d.min_employees,
            max_employees: d.max_employees,
            employee_step: d.employee_step,
        }
    }
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridCellC3Dto {
    day_offset: i64,
    final_report_ymd: i64,
    employee_count: i64,
    bdsg_38_dpo_required: bool,
    dpo_violation_strict: bool,
    bsig_final_report_time_barred: bool,
    strict_compliant: bool,
    safe_corners_count: i64,
    universally_safe_all_32_corners: bool,
    deontic_gdpr_processing_forbidden_strict: bool,
    deontic_incident_breach_strict: bool,
    horty_dora_nis2_aml_cls: i64,
}

impl From<PhaseGridCellC3> for PhaseGridCellC3Dto {
    fn from(c: PhaseGridCellC3) -> Self {
        Self {
            day_offset: c.day_offset,
            final_report_ymd: c.final_report_ymd,
            employee_count: c.employee_count,
            bdsg_38_dpo_required: c.bdsg_38_dpo_required,
            dpo_violation_strict: c.dpo_violation_strict,
            bsig_final_report_time_barred: c.bsig_final_report_time_barred,
            strict_compliant: c.strict_compliant,
            safe_corners_count: c.safe_corners_count,
            universally_safe_all_32_corners: c.universally_safe_all_32_corners,
            deontic_gdpr_processing_forbidden_strict: c.deontic_gdpr_processing_forbidden_strict,
            deontic_incident_breach_strict: c.deontic_incident_breach_strict,
            horty_dora_nis2_aml_cls: c.horty_dora_nis2_aml_cls,
        }
    }
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
struct PhaseGridResultC3Dto {
    day_offsets: Vec<i64>,
    employee_counts: Vec<i64>,
    cells: Vec<PhaseGridCellC3Dto>,
    total_cells: i64,
    universally_safe_cells: i64,
    dpo_required_cells: i64,
    time_barred_cells: i64,
    cliff_dpo_employees: i64,
    cliff_bsig_final_report_margin_days: i64,
}

impl From<PhaseGridResultC3> for PhaseGridResultC3Dto {
    fn from(r: PhaseGridResultC3) -> Self {
        Self {
            day_offsets: r.day_offsets,
            employee_counts: r.employee_counts,
            cells: r.cells.into_iter().map(Into::into).collect(),
            total_cells: r.total_cells,
            universally_safe_cells: r.universally_safe_cells,
            dpo_required_cells: r.dpo_required_cells,
            time_barred_cells: r.time_barred_cells,
            cliff_dpo_employees: r.cliff_dpo_employees,
            cliff_bsig_final_report_margin_days: r.cliff_bsig_final_report_margin_days,
        }
    }
}

const fn default_c3_01_dto() -> EuDeRegulatoryInputDto {
    EuDeRegulatoryInputDto {
        is_financial_entity_dora: false,
        is_important_nis2_entity: false,
        is_aml_obligated_gwg: false,
        is_public_authority_land: false,
        holiday_mask: 0,
        employee_count: 19,
        gdpr_art6_basis_present: true,
        relies_on_bdsg_26_or_ldsg_without_art88_2: false,
        art88_2_safeguards_documented: true,
        special_category_data_art9: false,
        bdsg_22_safeguards: true,
        automated_decision_art22_impact: false,
        human_review_substantive_epistemic: 3,
        cross_border_non_eea: false,
        transfer_supplementary_measures_epistemic: 3,
        ai_prohibited_art5_manipulation_or_social_score: false,
        ai_annex3_high_risk: false,
        ai_fraud_or_aml_exemption_5b: false,
        ai_profiling_natural_persons: false,
        art6_3_narrow_derogation_claimed: false,
        ai_gpai_model: false,
        ai_risk_mgmt_fria_present: true,
        ai_human_oversight_present: true,
        cyber_incident_occurred: false,
        incident_hours_since_detection: 0,
        incident_hours_since_classification: 0,
        dora_4h_initial_notified: true,
        bsig_24h_early_notified: true,
        gdpr_72h_notified: true,
        is_cross_border_nis2_dora: false,
        incident_year: 2026,
        incident_month: 5,
        incident_day: 4,
        final_report_year: 2026,
        final_report_month: 6,
        final_report_day: 1,
        aml_sar_filed_gwg_43: false,
        data_subject_access_req_art15: false,
        gwg_8_4_retention_active: false,
        retention_years_elapsed: 0,
        deletion_requested_art17: false,
        vendor_sla_waives_audit_or_subcontracting_unrestricted: false,
        gold_plating_contested: false,
        dpo_appointed_bdsg_38: false,
        as_of_ymd: 20_261_209,
        epistemic_mode: 1,
        enable_layer_b: true,
        enable_layer_c: true,
    }
}

#[wasm_bindgen]
pub fn eval_eu_de_regulatory_2026_json(input_json: &str) -> String {
    let dto: EuDeRegulatoryInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid EuDeRegulatoryInput JSON: {e}")),
    };
    let out: EuDeRegulatoryOutputDto = eval_eu_de_regulatory_2026(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn synthesize_compliance_repair_c3_json(input_json: &str) -> String {
    let dto: EuDeRegulatoryInputDto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid EuDeRegulatoryInput JSON: {e}")),
    };
    let out: ComplianceRepairOutputDto = synthesize_compliance_repair_c3(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn scan_cluster3_phase_grid_json(input_json: &str) -> String {
    let dto: PhaseGridRequestC3Dto = match serde_json::from_str(input_json) {
        Ok(d) => d,
        Err(e) => return input_err(format!("invalid PhaseGridRequestC3 JSON: {e}")),
    };
    let out: PhaseGridResultC3Dto = scan_cluster3_phase_grid(dto.into()).into();
    serde_json::to_string(&out).unwrap_or_else(|e| input_err(e.to_string()))
}

#[wasm_bindgen]
pub fn ping_cluster3_wasm() -> String {
    concat!(env!("CARGO_PKG_NAME"), " ", env!("CARGO_PKG_VERSION"), " ok").to_string()
}

#[wasm_bindgen]
pub fn default_c3_01_json() -> String {
    serde_json::to_string(&default_c3_01_dto()).unwrap_or_else(|e| input_err(e.to_string()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_wasm_cluster3_endpoints() {
        assert_eq!(ping_cluster3_wasm(), "normvm-wasm-cluster3 0.1.0 ok");
        let c3_01 = default_c3_01_json();
        let eval_out: serde_json::Value =
            serde_json::from_str(&eval_eu_de_regulatory_2026_json(&c3_01)).unwrap();
        assert_eq!(eval_out["strict_compliant"], true);
        assert_eq!(eval_out["safe_corners_count"], 32);
        assert_eq!(eval_out["universally_safe_all_32_corners"], true);

        let mut c3_03: serde_json::Value = serde_json::from_str(&c3_01).unwrap();
        c3_03["employee_count"] = serde_json::json!(20);
        let synth_out: serde_json::Value =
            serde_json::from_str(&synthesize_compliance_repair_c3_json(&c3_03.to_string())).unwrap();
        assert_eq!(synth_out["found"], true);
        assert_eq!(synth_out["action_mask"], 1);
        assert_eq!(synth_out["total_cost_cents"], 400_000);
        assert_eq!(synth_out["safe_corners_after"], 32);

        let mut grid_base: serde_json::Value = serde_json::from_str(&c3_01).unwrap();
        grid_base["is_important_nis2_entity"] = serde_json::json!(true);
        grid_base["cyber_incident_occurred"] = serde_json::json!(true);
        grid_base["holiday_mask"] = serde_json::json!(1);
        grid_base["final_report_year"] = serde_json::json!(2026);
        grid_base["final_report_month"] = serde_json::json!(6);
        grid_base["final_report_day"] = serde_json::json!(4);
        let scan_req = serde_json::json!({
            "base_input": grid_base,
            "max_day_offset": 4,
            "day_step": 2,
            "min_employees": 18,
            "max_employees": 21,
            "employee_step": 1
        })
        .to_string();
        let scan_out: serde_json::Value =
            serde_json::from_str(&scan_cluster3_phase_grid_json(&scan_req)).unwrap();
        assert_eq!(scan_out["total_cells"], 12);
        assert_eq!(scan_out["cliff_dpo_employees"], 20);
        assert_eq!(scan_out["cliff_bsig_final_report_margin_days"], 1);
    }
}
