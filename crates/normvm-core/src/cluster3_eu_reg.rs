// SPDX-License-Identifier: EUPL-1.2
// SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

use alloc::vec::Vec;

use crate::deadlines_bgb::{
    add_days, add_months_clamped, bgb_193_shift, days_from_civil, days_in_month, DateYMD,
};
use crate::deontic::{
    eval_static_deontic_action, eval_static_outcomes_ctx, BurdenBearer, EpistemicMode, EvalContext,
    Modality, RuleLayer, RuleOutcome, StaticNormRule,
};
use crate::horty::{eval_horty_slice, PrecedentCase};

pub const RANK_LEVEL0_EUGH: i64 = 3_900;
pub const RANK_LEVEL0_EU_SPECIALIS: i64 = 3_600;
pub const RANK_LEVEL0_EU_GENERAL: i64 = 3_500;
pub const RANK_LEVEL0_EU_DIRECTIVE: i64 = 3_200;
pub const RANK_LEVEL1_BUND: i64 = 2_500;
pub const RANK_LEVEL2_LAND: i64 = 1_500;
pub const RANK_LAYER_C_SLA: i64 = 500;

pub const AI_ACT_ART5_EFFECTIVE_YMD: i64 = 20_250_202;
pub const AI_ACT_GPAI_EFFECTIVE_YMD: i64 = 20_250_802;
pub const AI_ACT_ANNEX3_EFFECTIVE_YMD: i64 = 20_260_802;
pub const AI_ACT_ANNEX1_EFFECTIVE_YMD: i64 = 20_270_802;

pub const BDSG_38_DPO_EMPLOYEE_THRESHOLD: i64 = 20;
pub const DORA_INITIAL_NOTIFY_HOURS: i64 = 4;
pub const BSIG_EARLY_NOTIFY_HOURS: i64 = 24;
pub const GDPR_NOTIFY_HOURS: i64 = 72;
pub const BSIG_FINAL_REPORT_MONTHS: i64 = 1;
pub const GWG_8_4_STANDARD_RETENTION_YEARS: i64 = 5;
pub const GWG_8_4_MAX_RETENTION_YEARS: i64 = 10;

pub const ACT_PROCESS_DATA: i64 = 0;
pub const ACT_DEPLOY_AI: i64 = 1;
pub const ACT_INCIDENT_OPS: i64 = 2;
pub const ACT_SAR_DISCLOSE: i64 = 3;
pub const ACT_SLA_CLAUSE: i64 = 4;
pub const ACT_OMIT_ALL: i64 = 5;

pub const CONTESTED_DIM_K: i64 = 5;
pub const TOTAL_CORNERS: i64 = 32;

pub const REPAIR_COST_BIT0_GDPR_DPO_CENTS: i64 = 400_000;
pub const REPAIR_COST_BIT1_AI_OVERSIGHT_CENTS: i64 = 800_000;
pub const REPAIR_COST_BIT2_SLA_NOTIFY_CENTS: i64 = 300_000;
pub const REPAIR_COST_BIT3_AML_PURGE_CENTS: i64 = 200_000;
pub const REPAIR_COST_BIT4_SCHREMS2_CENTS: i64 = 600_000;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct EuDeRegulatoryInput {
    pub is_financial_entity_dora: bool,
    pub is_important_nis2_entity: bool,
    pub is_aml_obligated_gwg: bool,
    pub is_public_authority_land: bool,
    pub holiday_mask: i64,
    pub employee_count: i64,
    pub gdpr_art6_basis_present: bool,
    pub relies_on_bdsg_26_or_ldsg_without_art88_2: bool,
    pub art88_2_safeguards_documented: bool,
    pub special_category_data_art9: bool,
    pub bdsg_22_safeguards: bool,
    pub automated_decision_art22_impact: bool,
    pub human_review_substantive_epistemic: i64,
    pub cross_border_non_eea: bool,
    pub transfer_supplementary_measures_epistemic: i64,
    pub ai_prohibited_art5_manipulation_or_social_score: bool,
    pub ai_annex3_high_risk: bool,
    pub ai_fraud_or_aml_exemption_5b: bool,
    pub ai_profiling_natural_persons: bool,
    pub art6_3_narrow_derogation_claimed: bool,
    pub ai_gpai_model: bool,
    pub ai_risk_mgmt_fria_present: bool,
    pub ai_human_oversight_present: bool,
    pub cyber_incident_occurred: bool,
    pub incident_hours_since_detection: i64,
    pub incident_hours_since_classification: i64,
    pub dora_4h_initial_notified: bool,
    pub bsig_24h_early_notified: bool,
    pub gdpr_72h_notified: bool,
    pub is_cross_border_nis2_dora: bool,
    pub incident_year: i64,
    pub incident_month: i64,
    pub incident_day: i64,
    pub final_report_year: i64,
    pub final_report_month: i64,
    pub final_report_day: i64,
    pub aml_sar_filed_gwg_43: bool,
    pub data_subject_access_req_art15: bool,
    pub gwg_8_4_retention_active: bool,
    pub retention_years_elapsed: i64,
    pub deletion_requested_art17: bool,
    pub vendor_sla_waives_audit_or_subcontracting_unrestricted: bool,
    pub gold_plating_contested: bool,
    pub dpo_appointed_bdsg_38: bool,
    pub as_of_ymd: i64,
    pub epistemic_mode: i64,
    pub enable_layer_b: bool,
    pub enable_layer_c: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct EuDeRegulatoryOutput {
    pub gdpr_art6_missing: bool,
    pub eu_c34_21_bdsg26_ldsg_invalid: bool,
    pub special_category_art9_violation: bool,
    pub art22_schufa_violation_strict: bool,
    pub schrems2_transfer_violation_strict: bool,
    pub bdsg_38_dpo_required: bool,
    pub dpo_violation_strict: bool,
    pub ai_act_art5_in_force: bool,
    pub ai_act_gpai_in_force: bool,
    pub ai_act_annex3_in_force: bool,
    pub ai_act_annex1_in_force: bool,
    pub ai_art5_prohibited_triggered: bool,
    pub ai_annex3_high_risk_effective: bool,
    pub ai_art6_3_derogation_barred_profiling: bool,
    pub ai_annex3_violation_strict: bool,
    pub ai_gpai_violation_strict: bool,
    pub dora_lex_specialis_displaces_nis2: bool,
    pub dora_4h_missed_strict: bool,
    pub bsig_24h_missed_strict: bool,
    pub gdpr_72h_missed_strict: bool,
    pub bsig_final_report_1m_raw_ymd: i64,
    pub bsig_final_report_1m_shifted_ymd: i64,
    pub bsig_final_report_bgb193_shift_days: i64,
    pub bsig_final_report_margin_days: i64,
    pub bsig_final_report_time_barred: bool,
    pub sar_art15_gwg47_conflict_active: bool,
    pub gdpr_art17_retention_shielded: bool,
    pub gdpr_art17_retention_violation_strict: bool,
    pub sla_clause_defeated_by_statute: bool,
    pub lex_superior_eu_overrides_national: bool,
    pub strict_compliant: bool,
    pub safe_corners_count: i64,
    pub gdpr_compliant_corners_count: i64,
    pub ai_compliant_corners_count: i64,
    pub incident_compliant_corners_count: i64,
    pub universally_safe_all_32_corners: bool,
    pub deontic_gdpr_processing_forbidden_strict: bool,
    pub deontic_ai_deployment_forbidden_strict: bool,
    pub deontic_incident_breach_strict: bool,
    pub deontic_sar_double_bind_possible: bool,
    pub deontic_sla_clause_defeated: bool,
    pub horty_gdpr_schufa_schrems_cls: i64,
    pub horty_gdpr_schufa_schrems_delta_cost: i64,
    pub horty_ai_act_cls: i64,
    pub horty_dora_nis2_aml_cls: i64,
    pub missing_evidence_mask: i64,
    pub missing_evidence_count: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ComplianceRepairOutput {
    pub found: bool,
    pub action_mask: i64,
    pub total_cost_cents: i64,
    pub safe_corners_before: i64,
    pub safe_corners_after: i64,
    pub non_compliant_corners_after: i64,
    pub universally_safe_after: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct PhaseGridRequestC3 {
    pub base_input: EuDeRegulatoryInput,
    pub max_day_offset: i64,
    pub day_step: i64,
    pub min_employees: i64,
    pub max_employees: i64,
    pub employee_step: i64,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct PhaseGridCellC3 {
    pub day_offset: i64,
    pub final_report_ymd: i64,
    pub employee_count: i64,
    pub bdsg_38_dpo_required: bool,
    pub dpo_violation_strict: bool,
    pub bsig_final_report_time_barred: bool,
    pub strict_compliant: bool,
    pub safe_corners_count: i64,
    pub universally_safe_all_32_corners: bool,
    pub deontic_gdpr_processing_forbidden_strict: bool,
    pub deontic_incident_breach_strict: bool,
    pub horty_dora_nis2_aml_cls: i64,
}

#[derive(Debug, Clone, PartialEq, Eq, Hash)]
pub struct PhaseGridResultC3 {
    pub day_offsets: Vec<i64>,
    pub employee_counts: Vec<i64>,
    pub cells: Vec<PhaseGridCellC3>,
    pub total_cells: i64,
    pub universally_safe_cells: i64,
    pub dpo_required_cells: i64,
    pub time_barred_cells: i64,
    pub cliff_dpo_employees: i64,
    pub cliff_bsig_final_report_margin_days: i64,
}

#[inline]
const fn max0(x: i64) -> i64 {
    if x > 0 {
        x
    } else {
        0
    }
}

#[inline]
const fn norm_ep(x: i64) -> i64 {
    if x >= 0 && x <= 3 {
        x
    } else {
        0
    }
}

#[inline]
const fn clamp_i64(x: i64, lo: i64, hi: i64) -> i64 {
    if x < lo {
        lo
    } else if x > hi {
        hi
    } else {
        x
    }
}

#[inline]
const fn norm_date(y: i64, m: i64, d: i64) -> DateYMD {
    let cy = clamp_i64(y, 1900, 2400);
    let cm = clamp_i64(m, 1, 12);
    let dim = days_in_month(cy, cm);
    let cd = clamp_i64(d, 1, dim);
    DateYMD {
        year: cy,
        month: cm,
        day: cd,
    }
}

#[inline]
const fn ymd(d: DateYMD) -> i64 {
    d.year * 10_000 + d.month * 100 + d.day
}

#[inline]
const fn date_days(d: DateYMD) -> i64 {
    days_from_civil(d.year, d.month, d.day)
}

#[derive(Debug, Clone, Copy)]
struct NormalizedStateC3 {
    human_ep: i64,
    supp_ep: i64,
    det_h: i64,
    cls_h: i64,
    ret_yrs: i64,
    as_of: i64,
    ep_mode: i64,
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
    ai_annex3_obligations_met: bool,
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
}

const fn normalize_state(inp: &EuDeRegulatoryInput) -> NormalizedStateC3 {
    let emp_cnt = max0(inp.employee_count);
    let human_ep = norm_ep(inp.human_review_substantive_epistemic);
    let supp_ep = norm_ep(inp.transfer_supplementary_measures_epistemic);
    let det_h = max0(inp.incident_hours_since_detection);
    let cls_h = max0(inp.incident_hours_since_classification);
    let ret_yrs = max0(inp.retention_years_elapsed);
    let hmask = clamp_i64(inp.holiday_mask, 0, 255);
    let as_of = max0(inp.as_of_ymd);
    let ep_mode = if inp.epistemic_mode == 1 { 1 } else { 0 };

    let gdpr_art6_missing = !inp.gdpr_art6_basis_present;
    let eu_c34_21_bdsg26_ldsg_invalid =
        inp.relies_on_bdsg_26_or_ldsg_without_art88_2 && !inp.art88_2_safeguards_documented;
    let special_category_art9_violation = inp.special_category_data_art9 && !inp.bdsg_22_safeguards;
    let art22_schufa_violation_strict =
        inp.automated_decision_art22_impact && ((human_ep == 0) || (human_ep == 1 && ep_mode == 1));
    let schrems2_transfer_violation_strict =
        inp.cross_border_non_eea && ((supp_ep == 0) || (supp_ep == 1 && ep_mode == 1));
    let bdsg_38_dpo_required = emp_cnt >= BDSG_38_DPO_EMPLOYEE_THRESHOLD;
    let dpo_violation_strict =
        (bdsg_38_dpo_required || inp.is_public_authority_land) && !inp.dpo_appointed_bdsg_38;

    let ai_act_art5_in_force = as_of >= AI_ACT_ART5_EFFECTIVE_YMD;
    let ai_act_gpai_in_force = as_of >= AI_ACT_GPAI_EFFECTIVE_YMD;
    let ai_act_annex3_in_force = as_of >= AI_ACT_ANNEX3_EFFECTIVE_YMD;
    let ai_act_annex1_in_force = as_of >= AI_ACT_ANNEX1_EFFECTIVE_YMD;
    let ai_art5_prohibited_triggered =
        ai_act_art5_in_force && inp.ai_prohibited_art5_manipulation_or_social_score;
    let ai_annex3_high_risk_effective =
        inp.ai_annex3_high_risk && !inp.ai_fraud_or_aml_exemption_5b;
    let ai_art6_3_derogation_barred_profiling = ai_annex3_high_risk_effective
        && inp.art6_3_narrow_derogation_claimed
        && inp.ai_profiling_natural_persons;
    let ai_annex3_obligations_met =
        inp.ai_risk_mgmt_fria_present && inp.ai_human_oversight_present;
    let ai_annex3_violation_strict = ai_act_annex3_in_force
        && ai_annex3_high_risk_effective
        && !ai_annex3_obligations_met
        && (!inp.art6_3_narrow_derogation_claimed || inp.ai_profiling_natural_persons);
    let ai_gpai_violation_strict =
        ai_act_gpai_in_force && inp.ai_gpai_model && !inp.ai_risk_mgmt_fria_present;

    let dora_lex_specialis_displaces_nis2 = inp.is_financial_entity_dora;
    let dora_4h_missed_strict = inp.cyber_incident_occurred
        && inp.is_financial_entity_dora
        && !inp.dora_4h_initial_notified
        && (det_h > DORA_INITIAL_NOTIFY_HOURS)
        && (cls_h > DORA_INITIAL_NOTIFY_HOURS);
    let bsig_24h_missed_strict = inp.cyber_incident_occurred
        && !inp.is_financial_entity_dora
        && inp.is_important_nis2_entity
        && (det_h > BSIG_EARLY_NOTIFY_HOURS)
        && !inp.bsig_24h_early_notified
        && !inp.gold_plating_contested;
    let gdpr_72h_missed_strict =
        inp.cyber_incident_occurred && (det_h > GDPR_NOTIFY_HOURS) && !inp.gdpr_72h_notified;

    let (
        bsig_final_report_1m_raw_ymd,
        bsig_final_report_1m_shifted_ymd,
        bsig_final_report_bgb193_shift_days,
        bsig_final_report_margin_days,
        bsig_final_report_time_barred,
    ) = if inp.cyber_incident_occurred
        && (inp.is_financial_entity_dora || inp.is_important_nis2_entity)
    {
        let inc_date = norm_date(inp.incident_year, inp.incident_month, inp.incident_day);
        let fin_date = norm_date(
            inp.final_report_year,
            inp.final_report_month,
            inp.final_report_day,
        );
        let raw_date = add_months_clamped(inc_date, BSIG_FINAL_REPORT_MONTHS);
        let shifted_date = bgb_193_shift(raw_date, 0, hmask);
        let raw_days = date_days(raw_date);
        let shifted_days = date_days(shifted_date);
        let fin_days = date_days(fin_date);
        let shift_days = shifted_days - raw_days;
        let margin_days = shifted_days - fin_days;
        (
            ymd(raw_date),
            ymd(shifted_date),
            shift_days,
            margin_days,
            margin_days < 0,
        )
    } else {
        (0, 0, 0, 0, false)
    };

    let sar_art15_gwg47_conflict_active =
        inp.aml_sar_filed_gwg_43 && inp.data_subject_access_req_art15;
    let gdpr_art17_retention_shielded = inp.gwg_8_4_retention_active
        && inp.deletion_requested_art17
        && ((ret_yrs < GWG_8_4_STANDARD_RETENTION_YEARS)
            || (ret_yrs < GWG_8_4_MAX_RETENTION_YEARS && !inp.gold_plating_contested));
    let gdpr_art17_retention_violation_strict = inp.gwg_8_4_retention_active
        && inp.deletion_requested_art17
        && (ret_yrs >= GWG_8_4_MAX_RETENTION_YEARS);
    let sla_clause_defeated_by_statute =
        inp.enable_layer_c && inp.vendor_sla_waives_audit_or_subcontracting_unrestricted;
    let lex_superior_eu_overrides_national =
        eu_c34_21_bdsg26_ldsg_invalid || dora_lex_specialis_displaces_nis2;

    let strict_compliant = !gdpr_art6_missing
        && !eu_c34_21_bdsg26_ldsg_invalid
        && !special_category_art9_violation
        && !art22_schufa_violation_strict
        && !schrems2_transfer_violation_strict
        && !dpo_violation_strict
        && !ai_art5_prohibited_triggered
        && !ai_annex3_violation_strict
        && !ai_gpai_violation_strict
        && !dora_4h_missed_strict
        && !bsig_24h_missed_strict
        && !gdpr_72h_missed_strict
        && !bsig_final_report_time_barred
        && !gdpr_art17_retention_violation_strict
        && !sla_clause_defeated_by_statute;

    NormalizedStateC3 {
        human_ep,
        supp_ep,
        det_h,
        cls_h,
        ret_yrs,
        as_of,
        ep_mode,
        gdpr_art6_missing,
        eu_c34_21_bdsg26_ldsg_invalid,
        special_category_art9_violation,
        art22_schufa_violation_strict,
        schrems2_transfer_violation_strict,
        bdsg_38_dpo_required,
        dpo_violation_strict,
        ai_act_art5_in_force,
        ai_act_gpai_in_force,
        ai_act_annex3_in_force,
        ai_act_annex1_in_force,
        ai_art5_prohibited_triggered,
        ai_annex3_high_risk_effective,
        ai_art6_3_derogation_barred_profiling,
        ai_annex3_obligations_met,
        ai_annex3_violation_strict,
        ai_gpai_violation_strict,
        dora_lex_specialis_displaces_nis2,
        dora_4h_missed_strict,
        bsig_24h_missed_strict,
        gdpr_72h_missed_strict,
        bsig_final_report_1m_raw_ymd,
        bsig_final_report_1m_shifted_ymd,
        bsig_final_report_bgb193_shift_days,
        bsig_final_report_margin_days,
        bsig_final_report_time_barred,
        sar_art15_gwg47_conflict_active,
        gdpr_art17_retention_shielded,
        gdpr_art17_retention_violation_strict,
        sla_clause_defeated_by_statute,
        lex_superior_eu_overrides_national,
        strict_compliant,
    }
}

#[derive(Debug, Clone, Copy)]
struct CornerStatsC3 {
    safe_corners_count: i64,
    gdpr_compliant_corners_count: i64,
    ai_compliant_corners_count: i64,
    incident_compliant_corners_count: i64,
}

const fn eval_32_corners(inp: &EuDeRegulatoryInput, st: &NormalizedStateC3) -> CornerStatsC3 {
    let mut safe_corners_count = 0i64;
    let mut gdpr_compliant_corners_count = 0i64;
    let mut ai_compliant_corners_count = 0i64;
    let mut incident_compliant_corners_count = 0i64;

    let mut mask = 0i64;
    while mask < TOTAL_CORNERS {
        let c_0 = (mask & 1) != 0;
        let c_1 = (mask & 2) != 0;
        let c_2 = (mask & 4) != 0;
        let c_3 = (mask & 8) != 0;
        let c_4 = (mask & 16) != 0;

        let corner_sar_violation = st.sar_art15_gwg47_conflict_active && !c_0;
        let corner_art22_violation = inp.automated_decision_art22_impact
            && ((st.human_ep == 0)
                || (st.human_ep == 1 && st.ep_mode == 1)
                || (!c_1 && (st.human_ep == 2 || (st.human_ep == 1 && st.ep_mode == 0))));
        let corner_dpo_violation = if !st.dpo_violation_strict {
            false
        } else if !inp.is_public_authority_land && inp.gold_plating_contested {
            !c_2
        } else {
            true
        };
        let corner_retention_violation =
            if !(inp.gwg_8_4_retention_active && inp.deletion_requested_art17) {
                false
            } else if st.ret_yrs >= GWG_8_4_MAX_RETENTION_YEARS {
                true
            } else if st.ret_yrs >= GWG_8_4_STANDARD_RETENTION_YEARS {
                if inp.gold_plating_contested {
                    !c_2
                } else {
                    false
                }
            } else {
                false
            };
        let corner_bsig_24h_violation = if !(inp.cyber_incident_occurred
            && !inp.is_financial_entity_dora
            && inp.is_important_nis2_entity
            && (st.det_h > BSIG_EARLY_NOTIFY_HOURS)
            && !inp.bsig_24h_early_notified)
        {
            false
        } else if inp.gold_plating_contested {
            !c_2
        } else {
            true
        };
        let corner_ai_annex3_violation = if !(st.ai_act_annex3_in_force
            && st.ai_annex3_high_risk_effective
            && !st.ai_annex3_obligations_met)
        {
            false
        } else if inp.art6_3_narrow_derogation_claimed && !inp.ai_profiling_natural_persons {
            !c_3
        } else {
            true
        };
        let corner_schrems2_violation = inp.cross_border_non_eea
            && ((st.supp_ep == 0)
                || (st.supp_ep == 1 && st.ep_mode == 1)
                || (!c_4 && (st.supp_ep == 2 || (st.supp_ep == 1 && st.ep_mode == 0))));
        let corner_dora_4h_violation = if !(inp.cyber_incident_occurred
            && inp.is_financial_entity_dora
            && !inp.dora_4h_initial_notified)
        {
            false
        } else if (st.det_h > DORA_INITIAL_NOTIFY_HOURS) && (st.cls_h > DORA_INITIAL_NOTIFY_HOURS) {
            true
        } else {
            (st.det_h > DORA_INITIAL_NOTIFY_HOURS)
                && (st.cls_h <= DORA_INITIAL_NOTIFY_HOURS)
                && !c_4
        };

        let corner_gdpr_compliant = !st.gdpr_art6_missing
            && !st.eu_c34_21_bdsg26_ldsg_invalid
            && !st.special_category_art9_violation
            && !st.sla_clause_defeated_by_statute
            && !corner_sar_violation
            && !corner_art22_violation
            && !corner_dpo_violation
            && !corner_retention_violation
            && !corner_schrems2_violation;
        let corner_ai_compliant = !st.ai_art5_prohibited_triggered
            && !st.ai_gpai_violation_strict
            && !corner_ai_annex3_violation;
        let corner_incident_compliant = !st.gdpr_72h_missed_strict
            && !st.bsig_final_report_time_barred
            && !corner_dora_4h_violation
            && !corner_bsig_24h_violation;
        let corner_safe =
            corner_gdpr_compliant && corner_ai_compliant && corner_incident_compliant;

        if corner_gdpr_compliant {
            gdpr_compliant_corners_count += 1;
        }
        if corner_ai_compliant {
            ai_compliant_corners_count += 1;
        }
        if corner_incident_compliant {
            incident_compliant_corners_count += 1;
        }
        if corner_safe {
            safe_corners_count += 1;
        }

        mask += 1;
    }

    CornerStatsC3 {
        safe_corners_count,
        gdpr_compliant_corners_count,
        ai_compliant_corners_count,
        incident_compliant_corners_count,
    }
}

const HORTY_CASES_GDPR_SCHUFA_SCHREMS: [PrecedentCase; 6] = [
    PrecedentCase {
        case_id: 101,
        pro_mask: 31,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 102,
        pro_mask: 31,
        con_mask: 1,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 103,
        pro_mask: 31,
        con_mask: 2,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 104,
        pro_mask: 31,
        con_mask: 4,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 105,
        pro_mask: 31,
        con_mask: 8,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 106,
        pro_mask: 31,
        con_mask: 16,
        verdict: 1,
    },
];

const HORTY_CASES_AI_ACT: [PrecedentCase; 5] = [
    PrecedentCase {
        case_id: 201,
        pro_mask: 15,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 202,
        pro_mask: 15,
        con_mask: 1,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 203,
        pro_mask: 15,
        con_mask: 2,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 204,
        pro_mask: 15,
        con_mask: 4,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 205,
        pro_mask: 15,
        con_mask: 8,
        verdict: 1,
    },
];

const HORTY_CASES_DORA_NIS2_AML: [PrecedentCase; 6] = [
    PrecedentCase {
        case_id: 301,
        pro_mask: 31,
        con_mask: 0,
        verdict: 0,
    },
    PrecedentCase {
        case_id: 302,
        pro_mask: 31,
        con_mask: 1,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 303,
        pro_mask: 31,
        con_mask: 2,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 304,
        pro_mask: 31,
        con_mask: 4,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 305,
        pro_mask: 31,
        con_mask: 8,
        verdict: 1,
    },
    PrecedentCase {
        case_id: 306,
        pro_mask: 31,
        con_mask: 16,
        verdict: 1,
    },
];

fn build_deontic_rules(inp: &EuDeRegulatoryInput, st: &NormalizedStateC3) -> [StaticNormRule; 18] {
    let r5_pk = if !inp.automated_decision_art22_impact {
        0
    } else if (st.human_ep == 0) || (st.human_ep == 1 && st.ep_mode == 1) {
        3
    } else if st.human_ep == 3 {
        0
    } else {
        2
    };
    let r6_pk = if !inp.cross_border_non_eea {
        0
    } else if (st.supp_ep == 0) || (st.supp_ep == 1 && st.ep_mode == 1) {
        3
    } else if st.supp_ep == 3 {
        0
    } else {
        2
    };
    let r7_pk = if !st.dpo_violation_strict {
        0
    } else if !inp.is_public_authority_land && inp.gold_plating_contested {
        2
    } else {
        3
    };
    let r10_pk = if !(st.ai_annex3_high_risk_effective && !st.ai_annex3_obligations_met) {
        0
    } else if inp.art6_3_narrow_derogation_claimed && !inp.ai_profiling_natural_persons {
        2
    } else {
        3
    };
    let r11_pk = if !(inp.cyber_incident_occurred
        && inp.is_financial_entity_dora
        && !inp.dora_4h_initial_notified)
    {
        0
    } else if (st.det_h > DORA_INITIAL_NOTIFY_HOURS) && (st.cls_h > DORA_INITIAL_NOTIFY_HOURS) {
        3
    } else if (st.det_h > DORA_INITIAL_NOTIFY_HOURS) && (st.cls_h <= DORA_INITIAL_NOTIFY_HOURS) {
        2
    } else {
        0
    };
    let r12_pk = if !(inp.cyber_incident_occurred
        && !inp.is_financial_entity_dora
        && inp.is_important_nis2_entity
        && (st.det_h > BSIG_EARLY_NOTIFY_HOURS)
        && !inp.bsig_24h_early_notified)
    {
        0
    } else if inp.gold_plating_contested {
        2
    } else {
        3
    };
    let r18_pk = if !(inp.gwg_8_4_retention_active && inp.deletion_requested_art17) {
        0
    } else if st.ret_yrs >= GWG_8_4_MAX_RETENTION_YEARS {
        3
    } else if (st.ret_yrs >= GWG_8_4_STANDARD_RETENTION_YEARS) && inp.gold_plating_contested {
        2
    } else {
        0
    };

    let r1 = StaticNormRule {
        rule_id: 1,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if inp.gdpr_art6_basis_present { 3 } else { 0 },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r2 = StaticNormRule {
        rule_id: 2,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: if inp.is_public_authority_land {
            RANK_LEVEL2_LAND
        } else {
            RANK_LEVEL1_BUND
        },
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if inp.relies_on_bdsg_26_or_ldsg_without_art88_2 {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r3 = StaticNormRule {
        rule_id: 3,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: RANK_LEVEL0_EUGH,
        defeats: &[2],
        is_contested_bridge: false,
        premise_kind: if st.eu_c34_21_bdsg26_ldsg_invalid {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerBRichterrecht,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r4 = StaticNormRule {
        rule_id: 4,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[2],
        is_contested_bridge: false,
        premise_kind: if st.gdpr_art6_missing
            || st.special_category_art9_violation
            || st.eu_c34_21_bdsg26_ldsg_invalid
        {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r5 = StaticNormRule {
        rule_id: 5,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: RANK_LEVEL0_EUGH,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: r5_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerBRichterrecht,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r6 = StaticNormRule {
        rule_id: 6,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: RANK_LEVEL0_EUGH,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: r6_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerBRichterrecht,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r7 = StaticNormRule {
        rule_id: 7,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: RANK_LEVEL1_BUND,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: r7_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r8 = StaticNormRule {
        rule_id: 8,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_DEPLOY_AI,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if inp.ai_prohibited_art5_manipulation_or_social_score {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: AI_ACT_ART5_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };
    let r9 = StaticNormRule {
        rule_id: 9,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_DEPLOY_AI,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if inp.ai_gpai_model && !inp.ai_risk_mgmt_fria_present {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: AI_ACT_GPAI_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };
    let r10 = StaticNormRule {
        rule_id: 10,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_DEPLOY_AI,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: r10_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: AI_ACT_ANNEX3_EFFECTIVE_YMD,
        valid_to_ymd: 99_991_231,
    };
    let r11 = StaticNormRule {
        rule_id: 11,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_INCIDENT_OPS,
        priority_rank: RANK_LEVEL0_EU_SPECIALIS,
        defeats: &[12],
        is_contested_bridge: false,
        premise_kind: r11_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r12 = StaticNormRule {
        rule_id: 12,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_INCIDENT_OPS,
        priority_rank: if inp.gold_plating_contested {
            RANK_LEVEL0_EU_DIRECTIVE
        } else {
            RANK_LEVEL1_BUND
        },
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: r12_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r13 = StaticNormRule {
        rule_id: 13,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_INCIDENT_OPS,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if st.gdpr_72h_missed_strict || st.bsig_final_report_time_barred {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r14 = StaticNormRule {
        rule_id: 14,
        modality: Modality::Obligated.to_i64(),
        target_action: ACT_SAR_DISCLOSE,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if inp.data_subject_access_req_art15 {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r15 = StaticNormRule {
        rule_id: 15,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_SAR_DISCLOSE,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: true,
        premise_kind: if st.sar_art15_gwg47_conflict_active {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r16 = StaticNormRule {
        rule_id: 16,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_SLA_CLAUSE,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[17],
        is_contested_bridge: false,
        premise_kind: if inp.vendor_sla_waives_audit_or_subcontracting_unrestricted {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r17 = StaticNormRule {
        rule_id: 17,
        modality: Modality::Permitted.to_i64(),
        target_action: ACT_SLA_CLAUSE,
        priority_rank: RANK_LAYER_C_SLA,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: if inp.vendor_sla_waives_audit_or_subcontracting_unrestricted {
            3
        } else {
            0
        },
        premise_env_id: 0,
        beneficiary: BurdenBearer::Respondent,
        premise_burden: BurdenBearer::Respondent,
        rule_layer: RuleLayer::LayerCContract,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };
    let r18 = StaticNormRule {
        rule_id: 18,
        modality: Modality::Forbidden.to_i64(),
        target_action: ACT_PROCESS_DATA,
        priority_rank: RANK_LEVEL0_EU_GENERAL,
        defeats: &[],
        is_contested_bridge: false,
        premise_kind: r18_pk,
        premise_env_id: 0,
        beneficiary: BurdenBearer::Claimant,
        premise_burden: BurdenBearer::Claimant,
        rule_layer: RuleLayer::LayerALiteral,
        valid_from_ymd: 0,
        valid_to_ymd: 99_991_231,
    };

    [
        r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18,
    ]
}

#[inline]
const fn bit(cond: bool, shift: u32) -> i64 {
    if cond {
        1i64 << shift
    } else {
        0
    }
}

pub fn eval_eu_de_regulatory_2026(input: EuDeRegulatoryInput) -> EuDeRegulatoryOutput {
    let st = normalize_state(&input);
    let corners = eval_32_corners(&input, &st);

    let ctx = EvalContext {
        mode: EpistemicMode::from_i64(st.ep_mode),
        as_of_ymd: st.as_of,
        enable_layer_b: input.enable_layer_b,
        enable_layer_c: input.enable_layer_c,
    };
    let rules = build_deontic_rules(&input, &st);
    let base_outcomes = eval_static_outcomes_ctx(ctx, &rules);
    let proc_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_PROCESS_DATA);
    let ai_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_DEPLOY_AI);
    let inc_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_INCIDENT_OPS);
    let sar_st = eval_static_deontic_action(&rules, &base_outcomes, ACT_SAR_DISCLOSE);
    let deontic_sla_clause_defeated = base_outcomes[16] == RuleOutcome::Defeated;

    // HORTY_SPACE_1_GDPR_SCHUFA_SCHREMS
    let h1_pro = bit(input.gdpr_art6_basis_present, 0)
        | bit(!st.eu_c34_21_bdsg26_ldsg_invalid, 1)
        | bit(!st.special_category_art9_violation, 2)
        | bit(!input.automated_decision_art22_impact || st.human_ep == 3, 3)
        | bit(!input.cross_border_non_eea || st.supp_ep == 3, 4);
    let h1_con = bit(st.gdpr_art6_missing, 0)
        | bit(st.eu_c34_21_bdsg26_ldsg_invalid, 1)
        | bit(st.special_category_art9_violation, 2)
        | bit(st.art22_schufa_violation_strict, 3)
        | bit(st.schrems2_transfer_violation_strict, 4);
    let h1_out = eval_horty_slice(&HORTY_CASES_GDPR_SCHUFA_SCHREMS, h1_pro, h1_con);

    // HORTY_SPACE_2_AI_ACT
    let h2_pro = bit(!st.ai_art5_prohibited_triggered, 0)
        | bit(
            !st.ai_act_annex3_in_force
                || !st.ai_annex3_high_risk_effective
                || st.ai_annex3_obligations_met,
            1,
        )
        | bit(
            !st.ai_act_gpai_in_force || !input.ai_gpai_model || input.ai_risk_mgmt_fria_present,
            2,
        )
        | bit(!st.ai_art6_3_derogation_barred_profiling, 3);
    let h2_con = bit(st.ai_art5_prohibited_triggered, 0)
        | bit(st.ai_annex3_violation_strict, 1)
        | bit(st.ai_gpai_violation_strict, 2)
        | bit(st.ai_art6_3_derogation_barred_profiling, 3);
    let h2_out = eval_horty_slice(&HORTY_CASES_AI_ACT, h2_pro, h2_con);

    // HORTY_SPACE_3_DORA_NIS2_AML
    let h3_pro = bit(
        !st.dora_4h_missed_strict
            && !(input.cyber_incident_occurred
                && input.is_financial_entity_dora
                && !input.dora_4h_initial_notified
                && st.det_h > DORA_INITIAL_NOTIFY_HOURS),
        0,
    ) | bit(
        !st.bsig_24h_missed_strict
            && !(input.cyber_incident_occurred
                && !input.is_financial_entity_dora
                && input.is_important_nis2_entity
                && st.det_h > BSIG_EARLY_NOTIFY_HOURS
                && !input.bsig_24h_early_notified),
        1,
    ) | bit(
        !st.gdpr_72h_missed_strict && !st.bsig_final_report_time_barred,
        2,
    ) | bit(
        !st.sar_art15_gwg47_conflict_active
            && !st.gdpr_art17_retention_violation_strict
            && !(input.gwg_8_4_retention_active
                && input.deletion_requested_art17
                && st.ret_yrs >= GWG_8_4_STANDARD_RETENTION_YEARS
                && input.gold_plating_contested),
        3,
    ) | bit(
        !st.sla_clause_defeated_by_statute && !st.dpo_violation_strict,
        4,
    );
    let h3_con = bit(st.dora_4h_missed_strict, 0)
        | bit(st.bsig_24h_missed_strict, 1)
        | bit(
            st.gdpr_72h_missed_strict || st.bsig_final_report_time_barred,
            2,
        )
        | bit(st.gdpr_art17_retention_violation_strict, 3)
        | bit(
            st.sla_clause_defeated_by_statute
                || (st.dpo_violation_strict && !input.gold_plating_contested),
            4,
        );
    let h3_out = eval_horty_slice(&HORTY_CASES_DORA_NIS2_AML, h3_pro, h3_con);

    let missing_evidence_mask = bit(input.automated_decision_art22_impact && st.human_ep == 1, 0)
        | bit(input.cross_border_non_eea && st.supp_ep == 1, 1);
    let missing_evidence_count = (missing_evidence_mask as u64).count_ones() as i64;

    EuDeRegulatoryOutput {
        gdpr_art6_missing: st.gdpr_art6_missing,
        eu_c34_21_bdsg26_ldsg_invalid: st.eu_c34_21_bdsg26_ldsg_invalid,
        special_category_art9_violation: st.special_category_art9_violation,
        art22_schufa_violation_strict: st.art22_schufa_violation_strict,
        schrems2_transfer_violation_strict: st.schrems2_transfer_violation_strict,
        bdsg_38_dpo_required: st.bdsg_38_dpo_required,
        dpo_violation_strict: st.dpo_violation_strict,
        ai_act_art5_in_force: st.ai_act_art5_in_force,
        ai_act_gpai_in_force: st.ai_act_gpai_in_force,
        ai_act_annex3_in_force: st.ai_act_annex3_in_force,
        ai_act_annex1_in_force: st.ai_act_annex1_in_force,
        ai_art5_prohibited_triggered: st.ai_art5_prohibited_triggered,
        ai_annex3_high_risk_effective: st.ai_annex3_high_risk_effective,
        ai_art6_3_derogation_barred_profiling: st.ai_art6_3_derogation_barred_profiling,
        ai_annex3_violation_strict: st.ai_annex3_violation_strict,
        ai_gpai_violation_strict: st.ai_gpai_violation_strict,
        dora_lex_specialis_displaces_nis2: st.dora_lex_specialis_displaces_nis2,
        dora_4h_missed_strict: st.dora_4h_missed_strict,
        bsig_24h_missed_strict: st.bsig_24h_missed_strict,
        gdpr_72h_missed_strict: st.gdpr_72h_missed_strict,
        bsig_final_report_1m_raw_ymd: st.bsig_final_report_1m_raw_ymd,
        bsig_final_report_1m_shifted_ymd: st.bsig_final_report_1m_shifted_ymd,
        bsig_final_report_bgb193_shift_days: st.bsig_final_report_bgb193_shift_days,
        bsig_final_report_margin_days: st.bsig_final_report_margin_days,
        bsig_final_report_time_barred: st.bsig_final_report_time_barred,
        sar_art15_gwg47_conflict_active: st.sar_art15_gwg47_conflict_active,
        gdpr_art17_retention_shielded: st.gdpr_art17_retention_shielded,
        gdpr_art17_retention_violation_strict: st.gdpr_art17_retention_violation_strict,
        sla_clause_defeated_by_statute: st.sla_clause_defeated_by_statute,
        lex_superior_eu_overrides_national: st.lex_superior_eu_overrides_national,
        strict_compliant: st.strict_compliant,
        safe_corners_count: corners.safe_corners_count,
        gdpr_compliant_corners_count: corners.gdpr_compliant_corners_count,
        ai_compliant_corners_count: corners.ai_compliant_corners_count,
        incident_compliant_corners_count: corners.incident_compliant_corners_count,
        universally_safe_all_32_corners: corners.safe_corners_count == TOTAL_CORNERS,
        deontic_gdpr_processing_forbidden_strict: proc_st.strict_forbidden,
        deontic_ai_deployment_forbidden_strict: ai_st.strict_forbidden,
        deontic_incident_breach_strict: inc_st.strict_forbidden,
        deontic_sar_double_bind_possible: sar_st.normative_deadlock_possible,
        deontic_sla_clause_defeated,
        horty_gdpr_schufa_schrems_cls: h1_out.classification,
        horty_gdpr_schufa_schrems_delta_cost: h1_out.delta_cost,
        horty_ai_act_cls: h2_out.classification,
        horty_dora_nis2_aml_cls: h3_out.classification,
        missing_evidence_mask,
        missing_evidence_count,
    }
}

#[inline]
const fn mask_cost_cents(act_mask: i64) -> i64 {
    (if (act_mask & 1) != 0 {
        REPAIR_COST_BIT0_GDPR_DPO_CENTS
    } else {
        0
    }) + (if (act_mask & 2) != 0 {
        REPAIR_COST_BIT1_AI_OVERSIGHT_CENTS
    } else {
        0
    }) + (if (act_mask & 4) != 0 {
        REPAIR_COST_BIT2_SLA_NOTIFY_CENTS
    } else {
        0
    }) + (if (act_mask & 8) != 0 {
        REPAIR_COST_BIT3_AML_PURGE_CENTS
    } else {
        0
    }) + (if (act_mask & 16) != 0 {
        REPAIR_COST_BIT4_SCHREMS2_CENTS
    } else {
        0
    })
}

#[inline]
const fn apply_repair_mask(input: &EuDeRegulatoryInput, act_mask: i64) -> EuDeRegulatoryInput {
    let mut patched = *input;
    if (act_mask & 1) != 0 {
        patched.gdpr_art6_basis_present = true;
        patched.art88_2_safeguards_documented = true;
        patched.bdsg_22_safeguards = true;
        patched.dpo_appointed_bdsg_38 = true;
    }
    if (act_mask & 2) != 0 {
        patched.ai_risk_mgmt_fria_present = true;
        patched.ai_human_oversight_present = true;
        patched.human_review_substantive_epistemic = 3;
    }
    if (act_mask & 4) != 0 {
        patched.vendor_sla_waives_audit_or_subcontracting_unrestricted = false;
        if max0(patched.incident_hours_since_classification) <= DORA_INITIAL_NOTIFY_HOURS {
            patched.dora_4h_initial_notified = true;
        }
        if patched.gold_plating_contested {
            patched.bsig_24h_early_notified = true;
        }
    }
    if (act_mask & 8) != 0 {
        patched.gwg_8_4_retention_active = false;
    }
    if (act_mask & 16) != 0 {
        patched.transfer_supplementary_measures_epistemic = 3;
    }
    patched
}

pub fn synthesize_compliance_repair_c3(input: EuDeRegulatoryInput) -> ComplianceRepairOutput {
    let base_st = normalize_state(&input);
    let base_corners = eval_32_corners(&input, &base_st);
    let safe_before = base_corners.safe_corners_count;

    if safe_before == TOTAL_CORNERS {
        return ComplianceRepairOutput {
            found: true,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: safe_before,
            safe_corners_after: safe_before,
            non_compliant_corners_after: 0,
            universally_safe_after: true,
        };
    }

    let mut best: Option<(i64, i64, CornerStatsC3)> = None;
    let mut act_mask = 1i64;
    while act_mask < TOTAL_CORNERS {
        let cost = mask_cost_cents(act_mask);
        if let Some((best_cost, best_mask, _)) = best {
            if cost > best_cost || (cost == best_cost && act_mask >= best_mask) {
                act_mask += 1;
                continue;
            }
        }
        let patched = apply_repair_mask(&input, act_mask);
        let st = normalize_state(&patched);
        let corners = eval_32_corners(&patched, &st);
        if corners.safe_corners_count == TOTAL_CORNERS {
            best = Some((cost, act_mask, corners));
        }
        act_mask += 1;
    }

    match best {
        Some((best_cost, best_mask, corners)) => ComplianceRepairOutput {
            found: true,
            action_mask: best_mask,
            total_cost_cents: best_cost,
            safe_corners_before: safe_before,
            safe_corners_after: corners.safe_corners_count,
            non_compliant_corners_after: TOTAL_CORNERS - corners.safe_corners_count,
            universally_safe_after: true,
        },
        None => ComplianceRepairOutput {
            found: false,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: safe_before,
            safe_corners_after: safe_before,
            non_compliant_corners_after: TOTAL_CORNERS - safe_before,
            universally_safe_after: false,
        },
    }
}

pub fn scan_cluster3_phase_grid(req: PhaseGridRequestC3) -> PhaseGridResultC3 {
    let max_day_offset = req.max_day_offset.clamp(1, 90);
    let day_step = req.day_step.clamp(1, 15);
    let min_employees = req.min_employees.clamp(0, 100);
    let max_employees = req.max_employees.clamp(min_employees, 100);
    let employee_step = req.employee_step.clamp(1, 10);

    let mut day_offsets = Vec::new();
    let mut d = 0i64;
    while d <= max_day_offset {
        day_offsets.push(d);
        d += day_step;
    }

    let mut employee_counts = Vec::new();
    let mut e = min_employees;
    while e <= max_employees {
        employee_counts.push(e);
        e += employee_step;
    }

    let base_final = norm_date(
        req.base_input.final_report_year,
        req.base_input.final_report_month,
        req.base_input.final_report_day,
    );

    let mut cells = Vec::with_capacity(day_offsets.len() * employee_counts.len());
    let mut universally_safe_cells = 0i64;
    let mut dpo_required_cells = 0i64;
    let mut time_barred_cells = 0i64;

    for &day_offset in &day_offsets {
        let shifted_final = add_days(base_final, day_offset);
        let final_report_ymd = ymd(shifted_final);
        let mut cached: [Option<EuDeRegulatoryOutput>; 2] = [None; 2];
        for &emp_cnt in &employee_counts {
            let slot = (max0(emp_cnt) >= BDSG_38_DPO_EMPLOYEE_THRESHOLD) as usize;
            let out = match cached[slot] {
                Some(out) => out,
                None => {
                    let mut cell_in = req.base_input;
                    cell_in.final_report_year = shifted_final.year;
                    cell_in.final_report_month = shifted_final.month;
                    cell_in.final_report_day = shifted_final.day;
                    cell_in.employee_count = emp_cnt;
                    let evaluated = eval_eu_de_regulatory_2026(cell_in);
                    cached[slot] = Some(evaluated);
                    evaluated
                }
            };
            if out.universally_safe_all_32_corners {
                universally_safe_cells += 1;
            }
            if out.bdsg_38_dpo_required {
                dpo_required_cells += 1;
            }
            if out.bsig_final_report_time_barred {
                time_barred_cells += 1;
            }

            cells.push(PhaseGridCellC3 {
                day_offset,
                final_report_ymd,
                employee_count: emp_cnt,
                bdsg_38_dpo_required: out.bdsg_38_dpo_required,
                dpo_violation_strict: out.dpo_violation_strict,
                bsig_final_report_time_barred: out.bsig_final_report_time_barred,
                strict_compliant: out.strict_compliant,
                safe_corners_count: out.safe_corners_count,
                universally_safe_all_32_corners: out.universally_safe_all_32_corners,
                deontic_gdpr_processing_forbidden_strict: out
                    .deontic_gdpr_processing_forbidden_strict,
                deontic_incident_breach_strict: out.deontic_incident_breach_strict,
                horty_dora_nis2_aml_cls: out.horty_dora_nis2_aml_cls,
            });
        }
    }

    let base_out = eval_eu_de_regulatory_2026(req.base_input);

    PhaseGridResultC3 {
        total_cells: cells.len() as i64,
        day_offsets,
        employee_counts,
        cells,
        universally_safe_cells,
        dpo_required_cells,
        time_barred_cells,
        cliff_dpo_employees: BDSG_38_DPO_EMPLOYEE_THRESHOLD,
        cliff_bsig_final_report_margin_days: base_out.bsig_final_report_margin_days,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const fn base_c3_01() -> EuDeRegulatoryInput {
        EuDeRegulatoryInput {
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
            as_of_ymd: 20261209,
            epistemic_mode: 1,
            enable_layer_b: true,
            enable_layer_c: true,
        }
    }

    const fn safe_eval_c3_01() -> EuDeRegulatoryOutput {
        EuDeRegulatoryOutput {
            gdpr_art6_missing: false,
            eu_c34_21_bdsg26_ldsg_invalid: false,
            special_category_art9_violation: false,
            art22_schufa_violation_strict: false,
            schrems2_transfer_violation_strict: false,
            bdsg_38_dpo_required: false,
            dpo_violation_strict: false,
            ai_act_art5_in_force: true,
            ai_act_gpai_in_force: true,
            ai_act_annex3_in_force: true,
            ai_act_annex1_in_force: false,
            ai_art5_prohibited_triggered: false,
            ai_annex3_high_risk_effective: false,
            ai_art6_3_derogation_barred_profiling: false,
            ai_annex3_violation_strict: false,
            ai_gpai_violation_strict: false,
            dora_lex_specialis_displaces_nis2: false,
            dora_4h_missed_strict: false,
            bsig_24h_missed_strict: false,
            gdpr_72h_missed_strict: false,
            bsig_final_report_1m_raw_ymd: 0,
            bsig_final_report_1m_shifted_ymd: 0,
            bsig_final_report_bgb193_shift_days: 0,
            bsig_final_report_margin_days: 0,
            bsig_final_report_time_barred: false,
            sar_art15_gwg47_conflict_active: false,
            gdpr_art17_retention_shielded: false,
            gdpr_art17_retention_violation_strict: false,
            sla_clause_defeated_by_statute: false,
            lex_superior_eu_overrides_national: false,
            strict_compliant: true,
            safe_corners_count: 32,
            gdpr_compliant_corners_count: 32,
            ai_compliant_corners_count: 32,
            incident_compliant_corners_count: 32,
            universally_safe_all_32_corners: true,
            deontic_gdpr_processing_forbidden_strict: false,
            deontic_ai_deployment_forbidden_strict: false,
            deontic_incident_breach_strict: false,
            deontic_sar_double_bind_possible: false,
            deontic_sla_clause_defeated: false,
            horty_gdpr_schufa_schrems_cls: 0,
            horty_gdpr_schufa_schrems_delta_cost: 0,
            horty_ai_act_cls: 0,
            horty_dora_nis2_aml_cls: 0,
            missing_evidence_mask: 0,
            missing_evidence_count: 0,
        }
    }

    const fn safe_synth_0() -> ComplianceRepairOutput {
        ComplianceRepairOutput {
            found: true,
            action_mask: 0,
            total_cost_cents: 0,
            safe_corners_before: 32,
            safe_corners_after: 32,
            non_compliant_corners_after: 0,
            universally_safe_after: true,
        }
    }

    #[test]
    fn test_all_24_cluster3_golden_fixtures() {
        let fixtures: [(&str, EuDeRegulatoryInput, EuDeRegulatoryOutput, ComplianceRepairOutput); 24] = [
            // C3-01
            (
                "C3-01",
                base_c3_01(),
                safe_eval_c3_01(),
                safe_synth_0(),
            ),
            // C3-02
            (
                "C3-02",
                base_c3_01(),
                safe_eval_c3_01(),
                safe_synth_0(),
            ),
            // C3-03
            (
                "C3-03",
                EuDeRegulatoryInput {
                    employee_count: 20,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    bdsg_38_dpo_required: true,
                    dpo_violation_strict: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    gdpr_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    horty_dora_nis2_aml_cls: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 1,
                    total_cost_cents: 400000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-04
            (
                "C3-04",
                EuDeRegulatoryInput {
                    employee_count: 20,
                    gold_plating_contested: true,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    bdsg_38_dpo_required: true,
                    dpo_violation_strict: true,
                    strict_compliant: false,
                    safe_corners_count: 16,
                    gdpr_compliant_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    horty_dora_nis2_aml_cls: 3,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 1,
                    total_cost_cents: 400000,
                    safe_corners_before: 16,
                    ..safe_synth_0()
                },
            ),
            // C3-05
            (
                "C3-05",
                EuDeRegulatoryInput {
                    is_public_authority_land: true,
                    relies_on_bdsg_26_or_ldsg_without_art88_2: true,
                    art88_2_safeguards_documented: false,
                    dpo_appointed_bdsg_38: true,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    eu_c34_21_bdsg26_ldsg_invalid: true,
                    lex_superior_eu_overrides_national: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    gdpr_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_gdpr_processing_forbidden_strict: true,
                    horty_gdpr_schufa_schrems_cls: 1,
                    horty_gdpr_schufa_schrems_delta_cost: 2,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 1,
                    total_cost_cents: 400000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-06
            (
                "C3-06",
                EuDeRegulatoryInput {
                    special_category_data_art9: true,
                    bdsg_22_safeguards: false,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    special_category_art9_violation: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    gdpr_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_gdpr_processing_forbidden_strict: true,
                    horty_gdpr_schufa_schrems_cls: 1,
                    horty_gdpr_schufa_schrems_delta_cost: 2,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 1,
                    total_cost_cents: 400000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-07
            (
                "C3-07",
                EuDeRegulatoryInput {
                    automated_decision_art22_impact: true,
                    human_review_substantive_epistemic: 0,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    art22_schufa_violation_strict: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    gdpr_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_gdpr_processing_forbidden_strict: true,
                    horty_gdpr_schufa_schrems_cls: 1,
                    horty_gdpr_schufa_schrems_delta_cost: 2,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 2,
                    total_cost_cents: 800000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-08
            (
                "C3-08",
                EuDeRegulatoryInput {
                    automated_decision_art22_impact: true,
                    human_review_substantive_epistemic: 1,
                    epistemic_mode: 0,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    safe_corners_count: 16,
                    gdpr_compliant_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    horty_gdpr_schufa_schrems_cls: 3,
                    horty_gdpr_schufa_schrems_delta_cost: 1,
                    missing_evidence_mask: 1,
                    missing_evidence_count: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 2,
                    total_cost_cents: 800000,
                    safe_corners_before: 16,
                    ..safe_synth_0()
                },
            ),
            // C3-09
            (
                "C3-09",
                EuDeRegulatoryInput {
                    automated_decision_art22_impact: true,
                    human_review_substantive_epistemic: 1,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    art22_schufa_violation_strict: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    gdpr_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_gdpr_processing_forbidden_strict: true,
                    horty_gdpr_schufa_schrems_cls: 1,
                    horty_gdpr_schufa_schrems_delta_cost: 2,
                    missing_evidence_mask: 1,
                    missing_evidence_count: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 2,
                    total_cost_cents: 800000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-10
            (
                "C3-10",
                EuDeRegulatoryInput {
                    cross_border_non_eea: true,
                    transfer_supplementary_measures_epistemic: 2,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    safe_corners_count: 16,
                    gdpr_compliant_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    horty_gdpr_schufa_schrems_cls: 3,
                    horty_gdpr_schufa_schrems_delta_cost: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 16,
                    total_cost_cents: 600000,
                    safe_corners_before: 16,
                    ..safe_synth_0()
                },
            ),
            // C3-11
            (
                "C3-11",
                EuDeRegulatoryInput {
                    ai_prohibited_art5_manipulation_or_social_score: true,
                    as_of_ymd: 20250115,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    ai_act_art5_in_force: false,
                    ai_act_gpai_in_force: false,
                    ai_act_annex3_in_force: false,
                    ..safe_eval_c3_01()
                },
                safe_synth_0(),
            ),
            // C3-12
            (
                "C3-12",
                EuDeRegulatoryInput {
                    ai_prohibited_art5_manipulation_or_social_score: true,
                    as_of_ymd: 20250301,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    ai_act_gpai_in_force: false,
                    ai_act_annex3_in_force: false,
                    ai_art5_prohibited_triggered: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    ai_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_ai_deployment_forbidden_strict: true,
                    horty_ai_act_cls: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    found: false,
                    safe_corners_before: 0,
                    safe_corners_after: 0,
                    non_compliant_corners_after: 32,
                    universally_safe_after: false,
                    ..safe_synth_0()
                },
            ),
            // C3-13
            (
                "C3-13",
                EuDeRegulatoryInput {
                    ai_gpai_model: true,
                    ai_risk_mgmt_fria_present: false,
                    as_of_ymd: 20250901,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    ai_act_annex3_in_force: false,
                    ai_gpai_violation_strict: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    ai_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_ai_deployment_forbidden_strict: true,
                    horty_ai_act_cls: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 2,
                    total_cost_cents: 800000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-14
            (
                "C3-14",
                EuDeRegulatoryInput {
                    ai_annex3_high_risk: true,
                    ai_fraud_or_aml_exemption_5b: true,
                    ai_risk_mgmt_fria_present: false,
                    ai_human_oversight_present: false,
                    as_of_ymd: 20260901,
                    ..base_c3_01()
                },
                safe_eval_c3_01(),
                safe_synth_0(),
            ),
            // C3-15
            (
                "C3-15",
                EuDeRegulatoryInput {
                    ai_annex3_high_risk: true,
                    art6_3_narrow_derogation_claimed: true,
                    ai_risk_mgmt_fria_present: false,
                    ai_human_oversight_present: false,
                    as_of_ymd: 20260901,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    ai_annex3_high_risk_effective: true,
                    safe_corners_count: 16,
                    ai_compliant_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    horty_ai_act_cls: 3,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 2,
                    total_cost_cents: 800000,
                    safe_corners_before: 16,
                    ..safe_synth_0()
                },
            ),
            // C3-16
            (
                "C3-16",
                EuDeRegulatoryInput {
                    ai_annex3_high_risk: true,
                    ai_profiling_natural_persons: true,
                    art6_3_narrow_derogation_claimed: true,
                    ai_risk_mgmt_fria_present: false,
                    ai_human_oversight_present: false,
                    as_of_ymd: 20270901,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    ai_act_annex1_in_force: true,
                    ai_annex3_high_risk_effective: true,
                    ai_art6_3_derogation_barred_profiling: true,
                    ai_annex3_violation_strict: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    ai_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_ai_deployment_forbidden_strict: true,
                    horty_ai_act_cls: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 2,
                    total_cost_cents: 800000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-17
            (
                "C3-17",
                EuDeRegulatoryInput {
                    is_financial_entity_dora: true,
                    is_important_nis2_entity: true,
                    cyber_incident_occurred: true,
                    incident_hours_since_detection: 30,
                    incident_hours_since_classification: 2,
                    bsig_24h_early_notified: false,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    dora_lex_specialis_displaces_nis2: true,
                    bsig_final_report_1m_raw_ymd: 20260604,
                    bsig_final_report_1m_shifted_ymd: 20260604,
                    bsig_final_report_margin_days: 3,
                    lex_superior_eu_overrides_national: true,
                    ..safe_eval_c3_01()
                },
                safe_synth_0(),
            ),
            // C3-18
            (
                "C3-18",
                EuDeRegulatoryInput {
                    is_financial_entity_dora: true,
                    cyber_incident_occurred: true,
                    incident_hours_since_detection: 6,
                    incident_hours_since_classification: 3,
                    dora_4h_initial_notified: false,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    dora_lex_specialis_displaces_nis2: true,
                    bsig_final_report_1m_raw_ymd: 20260604,
                    bsig_final_report_1m_shifted_ymd: 20260604,
                    bsig_final_report_margin_days: 3,
                    lex_superior_eu_overrides_national: true,
                    safe_corners_count: 16,
                    incident_compliant_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    horty_dora_nis2_aml_cls: 3,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 4,
                    total_cost_cents: 300000,
                    safe_corners_before: 16,
                    ..safe_synth_0()
                },
            ),
            // C3-19
            (
                "C3-19",
                EuDeRegulatoryInput {
                    is_important_nis2_entity: true,
                    holiday_mask: 1,
                    cyber_incident_occurred: true,
                    incident_hours_since_detection: 12,
                    final_report_day: 5,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    bsig_final_report_1m_raw_ymd: 20260604,
                    bsig_final_report_1m_shifted_ymd: 20260605,
                    bsig_final_report_bgb193_shift_days: 1,
                    ..safe_eval_c3_01()
                },
                safe_synth_0(),
            ),
            // C3-20
            (
                "C3-20",
                EuDeRegulatoryInput {
                    is_important_nis2_entity: true,
                    cyber_incident_occurred: true,
                    incident_hours_since_detection: 12,
                    final_report_day: 5,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    bsig_final_report_1m_raw_ymd: 20260604,
                    bsig_final_report_1m_shifted_ymd: 20260604,
                    bsig_final_report_margin_days: -1,
                    bsig_final_report_time_barred: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    incident_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_incident_breach_strict: true,
                    horty_dora_nis2_aml_cls: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    found: false,
                    safe_corners_before: 0,
                    safe_corners_after: 0,
                    non_compliant_corners_after: 32,
                    universally_safe_after: false,
                    ..safe_synth_0()
                },
            ),
            // C3-21
            (
                "C3-21",
                EuDeRegulatoryInput {
                    is_aml_obligated_gwg: true,
                    aml_sar_filed_gwg_43: true,
                    data_subject_access_req_art15: true,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    sar_art15_gwg47_conflict_active: true,
                    safe_corners_count: 16,
                    gdpr_compliant_corners_count: 16,
                    universally_safe_all_32_corners: false,
                    deontic_sar_double_bind_possible: true,
                    horty_dora_nis2_aml_cls: 3,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    found: false,
                    safe_corners_before: 16,
                    safe_corners_after: 16,
                    non_compliant_corners_after: 16,
                    universally_safe_after: false,
                    ..safe_synth_0()
                },
            ),
            // C3-22
            (
                "C3-22",
                EuDeRegulatoryInput {
                    is_aml_obligated_gwg: true,
                    gwg_8_4_retention_active: true,
                    retention_years_elapsed: 3,
                    deletion_requested_art17: true,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    gdpr_art17_retention_shielded: true,
                    ..safe_eval_c3_01()
                },
                safe_synth_0(),
            ),
            // C3-23
            (
                "C3-23",
                EuDeRegulatoryInput {
                    is_aml_obligated_gwg: true,
                    gwg_8_4_retention_active: true,
                    retention_years_elapsed: 11,
                    deletion_requested_art17: true,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    gdpr_art17_retention_violation_strict: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    gdpr_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_gdpr_processing_forbidden_strict: true,
                    horty_dora_nis2_aml_cls: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 8,
                    total_cost_cents: 200000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
            // C3-24
            (
                "C3-24",
                EuDeRegulatoryInput {
                    employee_count: 50,
                    cross_border_non_eea: true,
                    transfer_supplementary_measures_epistemic: 0,
                    ai_annex3_high_risk: true,
                    ai_risk_mgmt_fria_present: false,
                    ai_human_oversight_present: false,
                    vendor_sla_waives_audit_or_subcontracting_unrestricted: true,
                    as_of_ymd: 20260901,
                    ..base_c3_01()
                },
                EuDeRegulatoryOutput {
                    schrems2_transfer_violation_strict: true,
                    bdsg_38_dpo_required: true,
                    dpo_violation_strict: true,
                    ai_annex3_high_risk_effective: true,
                    ai_annex3_violation_strict: true,
                    sla_clause_defeated_by_statute: true,
                    strict_compliant: false,
                    safe_corners_count: 0,
                    gdpr_compliant_corners_count: 0,
                    ai_compliant_corners_count: 0,
                    universally_safe_all_32_corners: false,
                    deontic_gdpr_processing_forbidden_strict: true,
                    deontic_ai_deployment_forbidden_strict: true,
                    deontic_sla_clause_defeated: true,
                    horty_gdpr_schufa_schrems_cls: 1,
                    horty_gdpr_schufa_schrems_delta_cost: 2,
                    horty_ai_act_cls: 1,
                    horty_dora_nis2_aml_cls: 1,
                    ..safe_eval_c3_01()
                },
                ComplianceRepairOutput {
                    action_mask: 23,
                    total_cost_cents: 2100000,
                    safe_corners_before: 0,
                    ..safe_synth_0()
                },
            ),
        ];
        for (id, inp, exp_ev, exp_sy) in fixtures {
            let got_ev = eval_eu_de_regulatory_2026(inp);
            assert_eq!(got_ev, exp_ev, "eval mismatch for {id}");
            let got_sy = synthesize_compliance_repair_c3(inp);
            assert_eq!(got_sy, exp_sy, "synth mismatch for {id}");
        }
    }

    #[test]
    fn test_scan_cluster3_phase_grid() {
        let mut base = base_c3_01();
        base.is_important_nis2_entity = true;
        base.cyber_incident_occurred = true;
        base.holiday_mask = 1;
        base.final_report_year = 2026;
        base.final_report_month = 6;
        base.final_report_day = 4;
        let res = scan_cluster3_phase_grid(PhaseGridRequestC3 {
            base_input: base,
            max_day_offset: 4,
            day_step: 2,
            min_employees: 18,
            max_employees: 21,
            employee_step: 1,
        });
        assert_eq!(res.total_cells, 12);
        assert_eq!(res.cliff_dpo_employees, 20);
        assert_eq!(res.cliff_bsig_final_report_margin_days, 1);
        assert_eq!(res.dpo_required_cells, 6);
        assert_eq!(res.time_barred_cells, 8);
        assert_eq!(res.universally_safe_cells, 2);
    }

    #[test]
    fn test_scan_cluster3_phase_grid_matches_direct_eval_across_dpo_threshold() {
        let cases = [
            ("private_no_dpo", false, false, 19, 0, 30),
            ("public_authority_no_dpo", true, false, 10, 0, 30),
            ("private_dpo_appointed", false, true, 50, 0, 30),
            ("base_excluded_from_grid", false, false, 50, 0, 19),
        ];

        for (label, is_public, dpo_appointed, base_emp, min_emp, max_emp) in cases {
            let mut base = base_c3_01();
            base.is_important_nis2_entity = true;
            base.cyber_incident_occurred = true;
            base.holiday_mask = 1;
            base.is_public_authority_land = is_public;
            base.dpo_appointed_bdsg_38 = dpo_appointed;
            base.employee_count = base_emp;
            base.final_report_year = 2026;
            base.final_report_month = 6;
            base.final_report_day = 3;

            let req = PhaseGridRequestC3 {
                base_input: base,
                max_day_offset: 4,
                day_step: 1,
                min_employees: min_emp,
                max_employees: max_emp,
                employee_step: 1,
            };
            let res = scan_cluster3_phase_grid(req);
            let base_final = norm_date(
                base.final_report_year,
                base.final_report_month,
                base.final_report_day,
            );
            let expected_base = eval_eu_de_regulatory_2026(base);
            assert_eq!(
                res.cliff_bsig_final_report_margin_days,
                expected_base.bsig_final_report_margin_days,
                "base margin mismatch for {label}"
            );

            let mut idx = 0usize;
            for &day_offset in &res.day_offsets {
                let shifted_final = add_days(base_final, day_offset);
                let final_report_ymd = ymd(shifted_final);
                for &emp_cnt in &res.employee_counts {
                    let mut cell_in = base;
                    cell_in.final_report_year = shifted_final.year;
                    cell_in.final_report_month = shifted_final.month;
                    cell_in.final_report_day = shifted_final.day;
                    cell_in.employee_count = emp_cnt;
                    let direct = eval_eu_de_regulatory_2026(cell_in);
                    let expected_cell = PhaseGridCellC3 {
                        day_offset,
                        final_report_ymd,
                        employee_count: emp_cnt,
                        bdsg_38_dpo_required: direct.bdsg_38_dpo_required,
                        dpo_violation_strict: direct.dpo_violation_strict,
                        bsig_final_report_time_barred: direct.bsig_final_report_time_barred,
                        strict_compliant: direct.strict_compliant,
                        safe_corners_count: direct.safe_corners_count,
                        universally_safe_all_32_corners: direct.universally_safe_all_32_corners,
                        deontic_gdpr_processing_forbidden_strict: direct
                            .deontic_gdpr_processing_forbidden_strict,
                        deontic_incident_breach_strict: direct.deontic_incident_breach_strict,
                        horty_dora_nis2_aml_cls: direct.horty_dora_nis2_aml_cls,
                    };
                    assert_eq!(
                        res.cells[idx], expected_cell,
                        "cell mismatch for {label} at day_offset={day_offset}, emp_cnt={emp_cnt}"
                    );
                    idx += 1;
                }
            }
            assert_eq!(idx, res.cells.len(), "cell count mismatch for {label}");
        }
    }
}
