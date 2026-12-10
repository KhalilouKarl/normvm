-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.EuDeRegulatory2026

namespace NormVM.Cluster3Witnesses

open NormVM.EuDeRegulatory2026

set_option maxRecDepth 4096

def c3FixtureCount : Nat := 24

-- C3-01: Healthy Baseline: GDPR Art. 6 lawful basis, 19 employees (<20 BDSG § 38), compliant SLA (32/32 safe, €0 repair)
def c3Fix01 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval01 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 32
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := true
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth01 : ComplianceRepairOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_01_eval_valid : evalEuDeRegulatory2026 c3Fix01 = c3ExpEval01 := by
  decide

theorem c3_fix_01_synth_valid : synthesizeComplianceRepairC3 c3Fix01 = c3ExpSynth01 := by
  decide

-- C3-02: BDSG § 38 Exact 19 vs 20 Employee Cliff (19 Employees): No DPO required under § 38(1) S. 1 (32/32 safe)
def c3Fix02 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval02 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 32
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := true
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth02 : ComplianceRepairOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_02_eval_valid : evalEuDeRegulatory2026 c3Fix02 = c3ExpEval02 := by
  decide

theorem c3_fix_02_synth_valid : synthesizeComplianceRepairC3 c3Fix02 = c3ExpSynth02 := by
  decide

-- C3-03: BDSG § 38 Exact 19 vs 20 Employee Cliff (20 Employees): DPO required, not appointed -> 0/32 safe -> cured by bit0 (€4,000)
def c3Fix03 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 20
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval03 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := true
    dpo_violation_strict := true
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 0
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth03 : ComplianceRepairOutput :=
  { found := true
    action_mask := 1
    total_cost_cents := 400000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_03_eval_valid : evalEuDeRegulatory2026 c3Fix03 = c3ExpEval03 := by
  decide

theorem c3_fix_03_synth_valid : synthesizeComplianceRepairC3 c3Fix03 = c3ExpSynth03 := by
  decide

-- C3-04: BDSG § 38 Contested Gold-Plating (c_2): 20 employees without DPO with gold_plating_contested=true -> 16/32 safe -> cured by bit0 (€4,000)
def c3Fix04 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 20
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := true
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval04 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := true
    dpo_violation_strict := true
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 16
    gdpr_compliant_corners_count := 16
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth04 : ComplianceRepairOutput :=
  { found := true
    action_mask := 1
    total_cost_cents := 400000
    safe_corners_before := 16
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_04_eval_valid : evalEuDeRegulatory2026 c3Fix04 = c3ExpEval04 := by
  decide

theorem c3_fix_04_synth_valid : synthesizeComplianceRepairC3 c3Fix04 = c3ExpSynth04 := by
  decide

-- C3-05: EuGH C-34/21 Lex Superior Override (Land LDSG 1500 < GDPR 3500 < EuGH 3900): Public authority relies on LDSG without Art. 88(2) safeguards -> cured by bit0 (€4,000)
def c3Fix05 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := true
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := true
    art88_2_safeguards_documented := false
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval05 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := true
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := true
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 0
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := true
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 1
    horty_gdpr_schufa_schrems_delta_cost := 2
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth05 : ComplianceRepairOutput :=
  { found := true
    action_mask := 1
    total_cost_cents := 400000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_05_eval_valid : evalEuDeRegulatory2026 c3Fix05 = c3ExpEval05 := by
  decide

theorem c3_fix_05_synth_valid : synthesizeComplianceRepairC3 c3Fix05 = c3ExpSynth05 := by
  decide

-- C3-06: GDPR Art. 9 + BDSG § 22 Missing Special-Category Safeguards -> 0/32 safe -> cured by bit0 (€4,000)
def c3Fix06 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := true
    bdsg_22_safeguards := false
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval06 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := true
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 0
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := true
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 1
    horty_gdpr_schufa_schrems_delta_cost := 2
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth06 : ComplianceRepairOutput :=
  { found := true
    action_mask := 1
    total_cost_cents := 400000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_06_eval_valid : evalEuDeRegulatory2026 c3Fix06 = c3ExpEval06 := by
  decide

theorem c3_fix_06_synth_valid : synthesizeComplianceRepairC3 c3Fix06 = c3ExpSynth06 := by
  decide

-- C3-07: GDPR Art. 22 / EuGH C-634/21 SCHUFA Rubber-Stamp (human_review=0): Strictly automated scoring prohibited -> cured by bit1 (€8,000)
def c3Fix07 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := true
    human_review_substantive_epistemic := 0
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval07 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := true
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 0
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := true
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 1
    horty_gdpr_schufa_schrems_delta_cost := 2
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth07 : ComplianceRepairOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 800000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_07_eval_valid : evalEuDeRegulatory2026 c3Fix07 = c3ExpEval07 := by
  decide

theorem c3_fix_07_synth_valid : synthesizeComplianceRepairC3 c3Fix07 = c3ExpSynth07 := by
  decide

-- C3-08: GDPR Art. 22 / SCHUFA MissingFact (1) in Advisory Mode (0): Contested c_1 (16/32 safe), missing_evidence_mask=1, Horty ContestedPenumbra -> cured by bit1 (€8,000)
def c3Fix08 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := true
    human_review_substantive_epistemic := 1
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 0
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval08 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 16
    gdpr_compliant_corners_count := 16
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 3
    horty_gdpr_schufa_schrems_delta_cost := 1
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 1
    missing_evidence_count := 1 }

def c3ExpSynth08 : ComplianceRepairOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 800000
    safe_corners_before := 16
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_08_eval_valid : evalEuDeRegulatory2026 c3Fix08 = c3ExpEval08 := by
  decide

theorem c3_fix_08_synth_valid : synthesizeComplianceRepairC3 c3Fix08 = c3ExpSynth08 := by
  decide

-- C3-09: Same Art. 22 / SCHUFA MissingFact (1) in NonLiquetZPO Mode (1): Respondent fails Art. 5(2) burden -> 0/32 safe (strict violation) -> cured by bit1 (€8,000)
def c3Fix09 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := true
    human_review_substantive_epistemic := 1
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval09 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := true
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 0
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := true
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 1
    horty_gdpr_schufa_schrems_delta_cost := 2
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 1
    missing_evidence_count := 1 }

def c3ExpSynth09 : ComplianceRepairOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 800000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_09_eval_valid : evalEuDeRegulatory2026 c3Fix09 = c3ExpEval09 := by
  decide

theorem c3_fix_09_synth_valid : synthesizeComplianceRepairC3 c3Fix09 = c3ExpSynth09 := by
  decide

-- C3-10: EuGH C-311/18 Schrems II Non-EEA Transfer Contested Safeguards (c_4, transfer_ep=2): 16/32 safe -> cured by bit4 (€6,000)
def c3Fix10 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := true
    transfer_supplementary_measures_epistemic := 2
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval10 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 16
    gdpr_compliant_corners_count := 16
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 3
    horty_gdpr_schufa_schrems_delta_cost := 1
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth10 : ComplianceRepairOutput :=
  { found := true
    action_mask := 16
    total_cost_cents := 600000
    safe_corners_before := 16
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_10_eval_valid : evalEuDeRegulatory2026 c3Fix10 = c3ExpEval10 := by
  decide

theorem c3_fix_10_synth_valid : synthesizeComplianceRepairC3 c3Fix10 = c3ExpSynth10 := by
  decide

-- C3-11: EU AI Act Bitemporal Epoch Pre-Art.5 (as_of=20250115 < 20250202): Prohibited AI rule not yet in force (32/32 safe)
def c3Fix11 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := true
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20250115
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval11 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := false
    ai_act_gpai_in_force := false
    ai_act_annex3_in_force := false
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 32
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := true
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth11 : ComplianceRepairOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_11_eval_valid : evalEuDeRegulatory2026 c3Fix11 = c3ExpEval11 := by
  decide

theorem c3_fix_11_synth_valid : synthesizeComplianceRepairC3 c3Fix11 = c3ExpSynth11 := by
  decide

-- C3-12: EU AI Act Bitemporal Epoch Art.5 In Force (as_of=20250301 >= 20250202): Social scoring / manipulation strictly prohibited (0/32 safe, UNSAT)
def c3Fix12 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := true
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20250301
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval12 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := false
    ai_act_annex3_in_force := false
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := true
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 0
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := true
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 1
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth12 : ComplianceRepairOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    non_compliant_corners_after := 32
    universally_safe_after := false }

theorem c3_fix_12_eval_valid : evalEuDeRegulatory2026 c3Fix12 = c3ExpEval12 := by
  decide

theorem c3_fix_12_synth_valid : synthesizeComplianceRepairC3 c3Fix12 = c3ExpSynth12 := by
  decide

-- C3-13: EU AI Act GPAI Epoch (as_of=20250901 >= 20250802): GPAI model missing technical risk documentation -> 0/32 safe -> cured by bit1 (€8,000)
def c3Fix13 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := true
    ai_risk_mgmt_fria_present := false
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20250901
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval13 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := false
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := true
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 0
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := true
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 1
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth13 : ComplianceRepairOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 800000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_13_eval_valid : evalEuDeRegulatory2026 c3Fix13 = c3ExpEval13 := by
  decide

theorem c3_fix_13_synth_valid : synthesizeComplianceRepairC3 c3Fix13 = c3ExpSynth13 := by
  decide

-- C3-14: EU AI Act Annex III Point 5(b) Fraud/AML Carve-Out (as_of=20260901): Exempted from Annex III high-risk obligations (32/32 safe)
def c3Fix14 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := true
    ai_fraud_or_aml_exemption_5b := true
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := false
    ai_human_oversight_present := false
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20260901
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval14 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 32
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := true
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth14 : ComplianceRepairOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_14_eval_valid : evalEuDeRegulatory2026 c3Fix14 = c3ExpEval14 := by
  decide

theorem c3_fix_14_synth_valid : synthesizeComplianceRepairC3 c3Fix14 = c3ExpSynth14 := by
  decide

-- C3-15: EU AI Act Art. 6(3) Narrow Derogation Contested (c_3, as_of=20260901): Non-profiling Annex III system claiming Art. 6(3) -> 16/32 safe -> cured by bit1 (€8,000)
def c3Fix15 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := true
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := true
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := false
    ai_human_oversight_present := false
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20260901
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval15 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := true
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 16
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 16
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 3
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth15 : ComplianceRepairOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 800000
    safe_corners_before := 16
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_15_eval_valid : evalEuDeRegulatory2026 c3Fix15 = c3ExpEval15 := by
  decide

theorem c3_fix_15_synth_valid : synthesizeComplianceRepairC3 c3Fix15 = c3ExpSynth15 := by
  decide

-- C3-16: EU AI Act Art. 6(3) Barred by Profiling + Annex I Epoch In Force (as_of=20270901 >= 20270802): Art. 6(3) subpara 3 mandatory high-risk -> 0/32 safe -> cured by bit1 (€8,000)
def c3Fix16 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := true
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := true
    art6_3_narrow_derogation_claimed := true
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := false
    ai_human_oversight_present := false
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20270901
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval16 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := true
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := true
    ai_art6_3_derogation_barred_profiling := true
    ai_annex3_violation_strict := true
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 0
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := true
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 1
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth16 : ComplianceRepairOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 800000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_16_eval_valid : evalEuDeRegulatory2026 c3Fix16 = c3ExpEval16 := by
  decide

theorem c3_fix_16_synth_valid : synthesizeComplianceRepairC3 c3Fix16 = c3ExpSynth16 := by
  decide

-- C3-17: DORA Lex Specialis Displaces BSIG-2025/NIS2 (3600 > 2500): Financial entity notified DORA 4h (bsig_24h=false ignored) -> 32/32 safe
def c3Fix17 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := true
    is_important_nis2_entity := true
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := true
    incident_hours_since_detection := 30
    incident_hours_since_classification := 2
    dora_4h_initial_notified := true
    bsig_24h_early_notified := false
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval17 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := true
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 20260604
    bsig_final_report_1m_shifted_ymd := 20260604
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 3
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := true
    strict_compliant := true
    safe_corners_count := 32
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := true
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth17 : ComplianceRepairOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_17_eval_valid : evalEuDeRegulatory2026 c3Fix17 = c3ExpEval17 := by
  decide

theorem c3_fix_17_synth_valid : synthesizeComplianceRepairC3 c3Fix17 = c3ExpSynth17 := by
  decide

-- C3-18: DORA Art. 19 Clock Ambiguity (det_h=6 > 4 && cls_h=3 <= 4, c_4): 16/32 safe -> cured by bit2 (€3,000)
def c3Fix18 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := true
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := true
    incident_hours_since_detection := 6
    incident_hours_since_classification := 3
    dora_4h_initial_notified := false
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval18 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := true
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 20260604
    bsig_final_report_1m_shifted_ymd := 20260604
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 3
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := true
    strict_compliant := true
    safe_corners_count := 16
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 16
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth18 : ComplianceRepairOutput :=
  { found := true
    action_mask := 4
    total_cost_cents := 300000
    safe_corners_before := 16
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_18_eval_valid : evalEuDeRegulatory2026 c3Fix18 = c3ExpEval18 := by
  decide

theorem c3_fix_18_synth_valid : synthesizeComplianceRepairC3 c3Fix18 = c3ExpSynth18 := by
  decide

-- C3-19: BSIG-2025 / DORA 1-Month Final Report in Bavaria DE-BY (holiday_mask=1): Fronleichnam 2026-06-04 shifts via BGB § 193 to 2026-06-05 (margin=0, 32/32 safe)
def c3Fix19 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := true
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 1
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := true
    incident_hours_since_detection := 12
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 5
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval19 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 20260604
    bsig_final_report_1m_shifted_ymd := 20260605
    bsig_final_report_bgb193_shift_days := 1
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 32
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := true
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth19 : ComplianceRepairOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_19_eval_valid : evalEuDeRegulatory2026 c3Fix19 = c3ExpEval19 := by
  decide

theorem c3_fix_19_synth_valid : synthesizeComplianceRepairC3 c3Fix19 = c3ExpSynth19 := by
  decide

-- C3-20: Same BSIG-2025 1-Month Final Report in Berlin DE-BE (holiday_mask=0): No Fronleichnam -> raw 2026-06-04, filed 2026-06-05 time-barred (margin=-1, 0/32 safe, UNSAT)
def c3Fix20 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := true
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := true
    incident_hours_since_detection := 12
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 5
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval20 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 20260604
    bsig_final_report_1m_shifted_ymd := 20260604
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := -1
    bsig_final_report_time_barred := true
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := true
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth20 : ComplianceRepairOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    non_compliant_corners_after := 32
    universally_safe_after := false }

theorem c3_fix_20_eval_valid : evalEuDeRegulatory2026 c3Fix20 = c3ExpEval20 := by
  decide

theorem c3_fix_20_synth_valid : synthesizeComplianceRepairC3 c3Fix20 = c3ExpSynth20 := by
  decide

-- C3-21: AML SAR (GwG § 43/47) vs GDPR Art. 15 Access Request (c_0): Deontic normative deadlock possible, 16/32 safe (UNSAT statutory double-bind)
def c3Fix21 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := true
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := true
    data_subject_access_req_art15 := true
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval21 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := true
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 16
    gdpr_compliant_corners_count := 16
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := true
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth21 : ComplianceRepairOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 16
    safe_corners_after := 16
    non_compliant_corners_after := 16
    universally_safe_after := false }

theorem c3_fix_21_eval_valid : evalEuDeRegulatory2026 c3Fix21 = c3ExpEval21 := by
  decide

theorem c3_fix_21_synth_valid : synthesizeComplianceRepairC3 c3Fix21 = c3ExpSynth21 := by
  decide

-- C3-22: GwG § 8(4) 5-Year Retention Shielding GDPR Art. 17 Deletion (3y elapsed): Lawful statutory retention shield (32/32 safe)
def c3Fix22 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := true
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := true
    retention_years_elapsed := 3
    deletion_requested_art17 := true
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval22 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := true
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := true
    safe_corners_count := 32
    gdpr_compliant_corners_count := 32
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := true
    deontic_gdpr_processing_forbidden_strict := false
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth22 : ComplianceRepairOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_22_eval_valid : evalEuDeRegulatory2026 c3Fix22 = c3ExpEval22 := by
  decide

theorem c3_fix_22_synth_valid : synthesizeComplianceRepairC3 c3Fix22 = c3ExpSynth22 := by
  decide

-- C3-23: GwG § 8(4) Expired 10-Year Retention Violating GDPR Art. 17 (11y elapsed) -> 0/32 safe -> cured by bit3 (€2,000 purge)
def c3Fix23 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := true
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 19
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := false
    transfer_supplementary_measures_epistemic := 3
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := false
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := true
    ai_human_oversight_present := true
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := true
    retention_years_elapsed := 11
    deletion_requested_art17 := true
    vendor_sla_waives_audit_or_subcontracting_unrestricted := false
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval23 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := false
    bdsg_38_dpo_required := false
    dpo_violation_strict := false
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := false
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := false
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := true
    sla_clause_defeated_by_statute := false
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 0
    ai_compliant_corners_count := 32
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := true
    deontic_ai_deployment_forbidden_strict := false
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := false
    horty_gdpr_schufa_schrems_cls := 0
    horty_gdpr_schufa_schrems_delta_cost := 0
    horty_ai_act_cls := 0
    horty_dora_nis2_aml_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth23 : ComplianceRepairOutput :=
  { found := true
    action_mask := 8
    total_cost_cents := 200000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_23_eval_valid : evalEuDeRegulatory2026 c3Fix23 = c3ExpEval23 := by
  decide

theorem c3_fix_23_synth_valid : synthesizeComplianceRepairC3 c3Fix23 = c3ExpSynth23 := by
  decide

-- C3-24: Multi-Defect Stack + Layer C Vendor SLA Defeated (3500 > 500): Missing DPO (50 emp) + Annex III AI (no FRIA) + SLA waiver + Schrems II -> mask=23 (bit0|bit1|bit2|bit4, €21,000)
def c3Fix24 : EuDeRegulatoryInput :=
  { is_financial_entity_dora := false
    is_important_nis2_entity := false
    is_aml_obligated_gwg := false
    is_public_authority_land := false
    holiday_mask := 0
    employee_count := 50
    gdpr_art6_basis_present := true
    relies_on_bdsg_26_or_ldsg_without_art88_2 := false
    art88_2_safeguards_documented := true
    special_category_data_art9 := false
    bdsg_22_safeguards := true
    automated_decision_art22_impact := false
    human_review_substantive_epistemic := 3
    cross_border_non_eea := true
    transfer_supplementary_measures_epistemic := 0
    ai_prohibited_art5_manipulation_or_social_score := false
    ai_annex3_high_risk := true
    ai_fraud_or_aml_exemption_5b := false
    ai_profiling_natural_persons := false
    art6_3_narrow_derogation_claimed := false
    ai_gpai_model := false
    ai_risk_mgmt_fria_present := false
    ai_human_oversight_present := false
    cyber_incident_occurred := false
    incident_hours_since_detection := 0
    incident_hours_since_classification := 0
    dora_4h_initial_notified := true
    bsig_24h_early_notified := true
    gdpr_72h_notified := true
    is_cross_border_nis2_dora := false
    incident_year := 2026
    incident_month := 5
    incident_day := 4
    final_report_year := 2026
    final_report_month := 6
    final_report_day := 1
    aml_sar_filed_gwg_43 := false
    data_subject_access_req_art15 := false
    gwg_8_4_retention_active := false
    retention_years_elapsed := 0
    deletion_requested_art17 := false
    vendor_sla_waives_audit_or_subcontracting_unrestricted := true
    gold_plating_contested := false
    dpo_appointed_bdsg_38 := false
    as_of_ymd := 20260901
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c3ExpEval24 : EuDeRegulatoryOutput :=
  { gdpr_art6_missing := false
    eu_c34_21_bdsg26_ldsg_invalid := false
    special_category_art9_violation := false
    art22_schufa_violation_strict := false
    schrems2_transfer_violation_strict := true
    bdsg_38_dpo_required := true
    dpo_violation_strict := true
    ai_act_art5_in_force := true
    ai_act_gpai_in_force := true
    ai_act_annex3_in_force := true
    ai_act_annex1_in_force := false
    ai_art5_prohibited_triggered := false
    ai_annex3_high_risk_effective := true
    ai_art6_3_derogation_barred_profiling := false
    ai_annex3_violation_strict := true
    ai_gpai_violation_strict := false
    dora_lex_specialis_displaces_nis2 := false
    dora_4h_missed_strict := false
    bsig_24h_missed_strict := false
    gdpr_72h_missed_strict := false
    bsig_final_report_1m_raw_ymd := 0
    bsig_final_report_1m_shifted_ymd := 0
    bsig_final_report_bgb193_shift_days := 0
    bsig_final_report_margin_days := 0
    bsig_final_report_time_barred := false
    sar_art15_gwg47_conflict_active := false
    gdpr_art17_retention_shielded := false
    gdpr_art17_retention_violation_strict := false
    sla_clause_defeated_by_statute := true
    lex_superior_eu_overrides_national := false
    strict_compliant := false
    safe_corners_count := 0
    gdpr_compliant_corners_count := 0
    ai_compliant_corners_count := 0
    incident_compliant_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_gdpr_processing_forbidden_strict := true
    deontic_ai_deployment_forbidden_strict := true
    deontic_incident_breach_strict := false
    deontic_sar_double_bind_possible := false
    deontic_sla_clause_defeated := true
    horty_gdpr_schufa_schrems_cls := 1
    horty_gdpr_schufa_schrems_delta_cost := 2
    horty_ai_act_cls := 1
    horty_dora_nis2_aml_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c3ExpSynth24 : ComplianceRepairOutput :=
  { found := true
    action_mask := 23
    total_cost_cents := 2100000
    safe_corners_before := 0
    safe_corners_after := 32
    non_compliant_corners_after := 0
    universally_safe_after := true }

theorem c3_fix_24_eval_valid : evalEuDeRegulatory2026 c3Fix24 = c3ExpEval24 := by
  decide

theorem c3_fix_24_synth_valid : synthesizeComplianceRepairC3 c3Fix24 = c3ExpSynth24 := by
  decide

-- C3-CE-1..C3-CE-6 Counterexample & Witness Theorems
theorem c3_ce_1_witness :
    (evalEuDeRegulatory2026 c3Fix02).bdsg_38_dpo_required = false ∧
    (evalEuDeRegulatory2026 c3Fix02).universally_safe_all_32_corners = true ∧
    (evalEuDeRegulatory2026 c3Fix03).bdsg_38_dpo_required = true ∧
    (evalEuDeRegulatory2026 c3Fix03).dpo_violation_strict = true ∧
    (synthesizeComplianceRepairC3 c3Fix03).action_mask = 1 ∧
    (evalEuDeRegulatory2026 c3Fix04).safe_corners_count = 16 ∧
    (evalEuDeRegulatory2026 c3Fix05).eu_c34_21_bdsg26_ldsg_invalid = true ∧
    (evalEuDeRegulatory2026 c3Fix05).lex_superior_eu_overrides_national = true ∧
    (evalEuDeRegulatory2026 c3Fix05).deontic_gdpr_processing_forbidden_strict = true := by
  simp only [c3_fix_02_eval_valid, c3_fix_03_eval_valid, c3_fix_03_synth_valid, c3_fix_04_eval_valid, c3_fix_05_eval_valid]
  decide

theorem c3_ce_2_witness :
    (evalEuDeRegulatory2026 c3Fix07).art22_schufa_violation_strict = true ∧
    (evalEuDeRegulatory2026 c3Fix07).deontic_gdpr_processing_forbidden_strict = true ∧
    (evalEuDeRegulatory2026 c3Fix08).art22_schufa_violation_strict = false ∧
    (evalEuDeRegulatory2026 c3Fix08).safe_corners_count = 16 ∧
    (evalEuDeRegulatory2026 c3Fix08).missing_evidence_mask = 1 ∧
    (evalEuDeRegulatory2026 c3Fix08).horty_gdpr_schufa_schrems_cls = 3 ∧
    (evalEuDeRegulatory2026 c3Fix09).art22_schufa_violation_strict = true ∧
    (evalEuDeRegulatory2026 c3Fix09).safe_corners_count = 0 ∧
    (evalEuDeRegulatory2026 c3Fix09).horty_gdpr_schufa_schrems_cls = 1 ∧
    (evalEuDeRegulatory2026 c3Fix10).safe_corners_count = 16 ∧
    (synthesizeComplianceRepairC3 c3Fix10).action_mask = 16 := by
  simp only [c3_fix_07_eval_valid, c3_fix_08_eval_valid, c3_fix_09_eval_valid, c3_fix_10_eval_valid, c3_fix_10_synth_valid]
  decide

theorem c3_ce_3_witness :
    (evalEuDeRegulatory2026 c3Fix11).ai_act_art5_in_force = false ∧
    (evalEuDeRegulatory2026 c3Fix11).universally_safe_all_32_corners = true ∧
    (evalEuDeRegulatory2026 c3Fix12).ai_act_art5_in_force = true ∧
    (evalEuDeRegulatory2026 c3Fix12).ai_art5_prohibited_triggered = true ∧
    (synthesizeComplianceRepairC3 c3Fix12).found = false ∧
    (evalEuDeRegulatory2026 c3Fix14).ai_annex3_high_risk_effective = false ∧
    (evalEuDeRegulatory2026 c3Fix14).universally_safe_all_32_corners = true ∧
    (evalEuDeRegulatory2026 c3Fix15).safe_corners_count = 16 ∧
    (evalEuDeRegulatory2026 c3Fix16).ai_art6_3_derogation_barred_profiling = true ∧
    (evalEuDeRegulatory2026 c3Fix16).ai_act_annex1_in_force = true ∧
    (synthesizeComplianceRepairC3 c3Fix16).action_mask = 2 := by
  simp only [c3_fix_11_eval_valid, c3_fix_12_eval_valid, c3_fix_12_synth_valid, c3_fix_14_eval_valid, c3_fix_15_eval_valid, c3_fix_16_eval_valid, c3_fix_16_synth_valid]
  decide

theorem c3_ce_4_witness :
    (evalEuDeRegulatory2026 c3Fix17).dora_lex_specialis_displaces_nis2 = true ∧
    (evalEuDeRegulatory2026 c3Fix17).bsig_24h_missed_strict = false ∧
    (evalEuDeRegulatory2026 c3Fix17).universally_safe_all_32_corners = true ∧
    (evalEuDeRegulatory2026 c3Fix18).dora_4h_missed_strict = false ∧
    (evalEuDeRegulatory2026 c3Fix18).safe_corners_count = 16 ∧
    (synthesizeComplianceRepairC3 c3Fix18).action_mask = 4 ∧
    (synthesizeComplianceRepairC3 c3Fix18).total_cost_cents = 300000 := by
  simp only [c3_fix_17_eval_valid, c3_fix_18_eval_valid, c3_fix_18_synth_valid]
  decide

theorem c3_ce_5_witness :
    (evalEuDeRegulatory2026 c3Fix19).bsig_final_report_1m_raw_ymd = 20260604 ∧
    (evalEuDeRegulatory2026 c3Fix19).bsig_final_report_1m_shifted_ymd = 20260605 ∧
    (evalEuDeRegulatory2026 c3Fix19).bsig_final_report_bgb193_shift_days = 1 ∧
    (evalEuDeRegulatory2026 c3Fix19).bsig_final_report_margin_days = 0 ∧
    (evalEuDeRegulatory2026 c3Fix19).bsig_final_report_time_barred = false ∧
    (evalEuDeRegulatory2026 c3Fix20).bsig_final_report_1m_shifted_ymd = 20260604 ∧
    (evalEuDeRegulatory2026 c3Fix20).bsig_final_report_margin_days = -1 ∧
    (evalEuDeRegulatory2026 c3Fix20).bsig_final_report_time_barred = true ∧
    (synthesizeComplianceRepairC3 c3Fix20).found = false := by
  simp only [c3_fix_19_eval_valid, c3_fix_20_eval_valid, c3_fix_20_synth_valid]
  decide

theorem c3_ce_6_witness :
    (evalEuDeRegulatory2026 c3Fix21).sar_art15_gwg47_conflict_active = true ∧
    (evalEuDeRegulatory2026 c3Fix21).deontic_sar_double_bind_possible = true ∧
    (evalEuDeRegulatory2026 c3Fix21).safe_corners_count = 16 ∧
    (synthesizeComplianceRepairC3 c3Fix21).found = false ∧
    (evalEuDeRegulatory2026 c3Fix22).gdpr_art17_retention_shielded = true ∧
    (evalEuDeRegulatory2026 c3Fix23).gdpr_art17_retention_violation_strict = true ∧
    (synthesizeComplianceRepairC3 c3Fix23).action_mask = 8 ∧
    (evalEuDeRegulatory2026 c3Fix24).sla_clause_defeated_by_statute = true ∧
    (evalEuDeRegulatory2026 c3Fix24).deontic_sla_clause_defeated = true ∧
    (synthesizeComplianceRepairC3 c3Fix24).action_mask = 23 ∧
    (synthesizeComplianceRepairC3 c3Fix24).total_cost_cents = 2100000 := by
  simp only [c3_fix_21_eval_valid, c3_fix_21_synth_valid, c3_fix_22_eval_valid, c3_fix_23_eval_valid, c3_fix_23_synth_valid, c3_fix_24_eval_valid, c3_fix_24_synth_valid]
  decide

def verifyCluster3Witnesses : Bool :=
  (evalEuDeRegulatory2026 c3Fix01 == c3ExpEval01 && synthesizeComplianceRepairC3 c3Fix01 == c3ExpSynth01) &&
  (evalEuDeRegulatory2026 c3Fix02 == c3ExpEval02 && synthesizeComplianceRepairC3 c3Fix02 == c3ExpSynth02) &&
  (evalEuDeRegulatory2026 c3Fix03 == c3ExpEval03 && synthesizeComplianceRepairC3 c3Fix03 == c3ExpSynth03) &&
  (evalEuDeRegulatory2026 c3Fix04 == c3ExpEval04 && synthesizeComplianceRepairC3 c3Fix04 == c3ExpSynth04) &&
  (evalEuDeRegulatory2026 c3Fix05 == c3ExpEval05 && synthesizeComplianceRepairC3 c3Fix05 == c3ExpSynth05) &&
  (evalEuDeRegulatory2026 c3Fix06 == c3ExpEval06 && synthesizeComplianceRepairC3 c3Fix06 == c3ExpSynth06) &&
  (evalEuDeRegulatory2026 c3Fix07 == c3ExpEval07 && synthesizeComplianceRepairC3 c3Fix07 == c3ExpSynth07) &&
  (evalEuDeRegulatory2026 c3Fix08 == c3ExpEval08 && synthesizeComplianceRepairC3 c3Fix08 == c3ExpSynth08) &&
  (evalEuDeRegulatory2026 c3Fix09 == c3ExpEval09 && synthesizeComplianceRepairC3 c3Fix09 == c3ExpSynth09) &&
  (evalEuDeRegulatory2026 c3Fix10 == c3ExpEval10 && synthesizeComplianceRepairC3 c3Fix10 == c3ExpSynth10) &&
  (evalEuDeRegulatory2026 c3Fix11 == c3ExpEval11 && synthesizeComplianceRepairC3 c3Fix11 == c3ExpSynth11) &&
  (evalEuDeRegulatory2026 c3Fix12 == c3ExpEval12 && synthesizeComplianceRepairC3 c3Fix12 == c3ExpSynth12) &&
  (evalEuDeRegulatory2026 c3Fix13 == c3ExpEval13 && synthesizeComplianceRepairC3 c3Fix13 == c3ExpSynth13) &&
  (evalEuDeRegulatory2026 c3Fix14 == c3ExpEval14 && synthesizeComplianceRepairC3 c3Fix14 == c3ExpSynth14) &&
  (evalEuDeRegulatory2026 c3Fix15 == c3ExpEval15 && synthesizeComplianceRepairC3 c3Fix15 == c3ExpSynth15) &&
  (evalEuDeRegulatory2026 c3Fix16 == c3ExpEval16 && synthesizeComplianceRepairC3 c3Fix16 == c3ExpSynth16) &&
  (evalEuDeRegulatory2026 c3Fix17 == c3ExpEval17 && synthesizeComplianceRepairC3 c3Fix17 == c3ExpSynth17) &&
  (evalEuDeRegulatory2026 c3Fix18 == c3ExpEval18 && synthesizeComplianceRepairC3 c3Fix18 == c3ExpSynth18) &&
  (evalEuDeRegulatory2026 c3Fix19 == c3ExpEval19 && synthesizeComplianceRepairC3 c3Fix19 == c3ExpSynth19) &&
  (evalEuDeRegulatory2026 c3Fix20 == c3ExpEval20 && synthesizeComplianceRepairC3 c3Fix20 == c3ExpSynth20) &&
  (evalEuDeRegulatory2026 c3Fix21 == c3ExpEval21 && synthesizeComplianceRepairC3 c3Fix21 == c3ExpSynth21) &&
  (evalEuDeRegulatory2026 c3Fix22 == c3ExpEval22 && synthesizeComplianceRepairC3 c3Fix22 == c3ExpSynth22) &&
  (evalEuDeRegulatory2026 c3Fix23 == c3ExpEval23 && synthesizeComplianceRepairC3 c3Fix23 == c3ExpSynth23) &&
  (evalEuDeRegulatory2026 c3Fix24 == c3ExpEval24 && synthesizeComplianceRepairC3 c3Fix24 == c3ExpSynth24)

theorem verifyCluster3Witnesses_valid : verifyCluster3Witnesses = true := by
  unfold verifyCluster3Witnesses
  simp only [c3_fix_01_eval_valid, c3_fix_01_synth_valid, c3_fix_02_eval_valid, c3_fix_02_synth_valid, c3_fix_03_eval_valid, c3_fix_03_synth_valid, c3_fix_04_eval_valid, c3_fix_04_synth_valid, c3_fix_05_eval_valid, c3_fix_05_synth_valid, c3_fix_06_eval_valid, c3_fix_06_synth_valid, c3_fix_07_eval_valid, c3_fix_07_synth_valid, c3_fix_08_eval_valid, c3_fix_08_synth_valid, c3_fix_09_eval_valid, c3_fix_09_synth_valid, c3_fix_10_eval_valid, c3_fix_10_synth_valid, c3_fix_11_eval_valid, c3_fix_11_synth_valid, c3_fix_12_eval_valid, c3_fix_12_synth_valid, c3_fix_13_eval_valid, c3_fix_13_synth_valid, c3_fix_14_eval_valid, c3_fix_14_synth_valid, c3_fix_15_eval_valid, c3_fix_15_synth_valid, c3_fix_16_eval_valid, c3_fix_16_synth_valid, c3_fix_17_eval_valid, c3_fix_17_synth_valid, c3_fix_18_eval_valid, c3_fix_18_synth_valid, c3_fix_19_eval_valid, c3_fix_19_synth_valid, c3_fix_20_eval_valid, c3_fix_20_synth_valid, c3_fix_21_eval_valid, c3_fix_21_synth_valid, c3_fix_22_eval_valid, c3_fix_22_synth_valid, c3_fix_23_eval_valid, c3_fix_23_synth_valid, c3_fix_24_eval_valid, c3_fix_24_synth_valid]
  decide

end NormVM.Cluster3Witnesses
