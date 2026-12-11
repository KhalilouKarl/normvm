-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.ProceduralAdmin2026

namespace NormVM.Cluster5ProcWitnesses

open NormVM.ProceduralAdmin2026

def c5pFixtureCount : Nat := 24

-- C5P-01: ZPO § 511 Exact €1,000.00 Boundary (Inadmissible without Leave) + Bavaria Fronleichnam Shift + Rosenberg NonLiquet Defeats Unproven Claim
def c5pFix01 : ZpoInput := { venue_general_or_29_ok := true, grievance_cents := 100000, leave_granted_511_2_2 := false, is_default_judgment_339 := false, service_abroad_339_2 := false, judgment_served_517 := true, event_year := 2026, event_month := 5, event_day := 4, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 1, claimant_fact_proven := false, respondent_defense_proven := false, epistemic_mode := 1 }
def c5pExp01 : ZpoOutput := { appeal_admissible_511 := false, brief_deadline_ymd := 20260706, claimant_claim_strict := false, deadline_ymd := 20260605, default_judgment_risk_331 := false, filing_timely := true, non_liquet_claim_defeated := true, respondent_defense_strict := false, venue_ok := true }
theorem c5p_witness_01 : evalZpo c5pFix01 = c5pExp01 := by decide

-- C5P-02: ZPO § 511 €1,000.01 Cliff (Admissible) + Berlin No Fronleichnam (Late on 2026-06-05) + Proven Claim Succeeds
def c5pFix02 : ZpoInput := { venue_general_or_29_ok := true, grievance_cents := 100001, leave_granted_511_2_2 := false, is_default_judgment_339 := false, service_abroad_339_2 := false, judgment_served_517 := true, event_year := 2026, event_month := 5, event_day := 4, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 0, claimant_fact_proven := true, respondent_defense_proven := false, epistemic_mode := 1 }
def c5pExp02 : ZpoOutput := { appeal_admissible_511 := true, brief_deadline_ymd := 20260706, claimant_claim_strict := true, deadline_ymd := 20260604, default_judgment_risk_331 := false, filing_timely := false, non_liquet_claim_defeated := false, respondent_defense_strict := false, venue_ok := true }
theorem c5p_witness_02 : evalZpo c5pFix02 = c5pExp02 := by decide

-- C5P-03: ZPO § 511(2) Nr. 2 Leave Granted Overrides €500 Value + Proven Respondent Defense Defeats Claim
def c5pFix03 : ZpoInput := { venue_general_or_29_ok := true, grievance_cents := 50000, leave_granted_511_2_2 := true, is_default_judgment_339 := false, service_abroad_339_2 := false, judgment_served_517 := true, event_year := 2026, event_month := 5, event_day := 4, filing_year := 2026, filing_month := 6, filing_day := 4, holiday_mask := 0, claimant_fact_proven := true, respondent_defense_proven := true, epistemic_mode := 1 }
def c5pExp03 : ZpoOutput := { appeal_admissible_511 := true, brief_deadline_ymd := 20260706, claimant_claim_strict := false, deadline_ymd := 20260604, default_judgment_risk_331 := false, filing_timely := true, non_liquet_claim_defeated := false, respondent_defense_strict := true, venue_ok := true }
theorem c5p_witness_03 : evalZpo c5pFix03 = c5pExp03 := by decide

-- C5P-04: ZPO § 339(1) Domestic 2-Week Default Judgment Einspruch (Bavaria Fronleichnam Shift 2026-06-04->05, Timely)
def c5pFix04 : ZpoInput := { venue_general_or_29_ok := true, grievance_cents := 200000, leave_granted_511_2_2 := false, is_default_judgment_339 := true, service_abroad_339_2 := false, judgment_served_517 := true, event_year := 2026, event_month := 5, event_day := 21, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 1, claimant_fact_proven := true, respondent_defense_proven := false, epistemic_mode := 1 }
def c5pExp04 : ZpoOutput := { appeal_admissible_511 := true, brief_deadline_ymd := 20260605, claimant_claim_strict := true, deadline_ymd := 20260605, default_judgment_risk_331 := false, filing_timely := true, non_liquet_claim_defeated := false, respondent_defense_strict := false, venue_ok := true }
theorem c5p_witness_04 : evalZpo c5pFix04 = c5pExp04 := by decide

-- C5P-05: ZPO § 339(2) Abroad Service 1-Month Einspruch Missed -> Default Judgment Risk
def c5pFix05 : ZpoInput := { venue_general_or_29_ok := true, grievance_cents := 200000, leave_granted_511_2_2 := false, is_default_judgment_339 := true, service_abroad_339_2 := true, judgment_served_517 := true, event_year := 2026, event_month := 5, event_day := 4, filing_year := 2026, filing_month := 6, filing_day := 10, holiday_mask := 0, claimant_fact_proven := true, respondent_defense_proven := false, epistemic_mode := 1 }
def c5pExp05 : ZpoOutput := { appeal_admissible_511 := true, brief_deadline_ymd := 20260604, claimant_claim_strict := true, deadline_ymd := 20260604, default_judgment_risk_331 := true, filing_timely := false, non_liquet_claim_defeated := false, respondent_defense_strict := false, venue_ok := true }
theorem c5p_witness_05 : evalZpo c5pFix05 = c5pExp05 := by decide

-- C5P-06: ZPO § 517 Unserved Judgment 5-Month + 1-Month Cap (6m Appeal / 7m Brief)
def c5pFix06 : ZpoInput := { venue_general_or_29_ok := false, grievance_cents := 500000, leave_granted_511_2_2 := false, is_default_judgment_339 := false, service_abroad_339_2 := false, judgment_served_517 := false, event_year := 2026, event_month := 1, event_day := 15, filing_year := 2026, filing_month := 7, filing_day := 15, holiday_mask := 0, claimant_fact_proven := false, respondent_defense_proven := false, epistemic_mode := 0 }
def c5pExp06 : ZpoOutput := { appeal_admissible_511 := true, brief_deadline_ymd := 20260817, claimant_claim_strict := false, deadline_ymd := 20260715, default_judgment_risk_331 := false, filing_timely := true, non_liquet_claim_defeated := false, respondent_defense_strict := false, venue_ok := false }
theorem c5p_witness_06 : evalZpo c5pFix06 = c5pExp06 := by decide

-- C5P-07: VwVfG § 41(2) PostModG 4-Day Postal Fiction + Bavaria Fronleichnam Shift (2026-06-04->05) + § 48(2) Trust Blocks Withdrawal
def c5pFix07 : VwvfgInput := { is_administrative_act_35 := true, dispatch_mode_41 := 0, dispatch_year := 2026, dispatch_month := 5, dispatch_day := 31, actual_receipt_days_after_dispatch := 0, holiday_mask := 1, is_lawful := false, nullity_catalogue_44_2 := false, grave_manifest_defect_44_1 := false, is_beneficial_money_va_48_2 := true, trust_worthy_48_2 := true, trust_excluded_48_2_s3 := false, fraud_or_coercion_48_2_s3_1 := false, years_since_knowledge_48_4 := 0, revocation_ground_49_2 := false }
def c5pExp07 : VwvfgOutput := { limitation_tolled_53 := true, revocation_49_permitted := false, service_effective_ymd := 20260605, va_legally_effective_43 := true, va_validity_code := 1, withdrawal_48_permitted := false }
theorem c5p_witness_07 : evalVwvfg c5pFix07 = c5pExp07 := by decide

-- C5P-08: VwVfG § 41(2) Berlin (No Fronleichnam -> 2026-06-04) + § 48(2) S. 3 Fraud Bypasses Trust AND 1-Year Cap
def c5pFix08 : VwvfgInput := { is_administrative_act_35 := true, dispatch_mode_41 := 0, dispatch_year := 2026, dispatch_month := 5, dispatch_day := 31, actual_receipt_days_after_dispatch := 0, holiday_mask := 0, is_lawful := false, nullity_catalogue_44_2 := false, grave_manifest_defect_44_1 := false, is_beneficial_money_va_48_2 := true, trust_worthy_48_2 := true, trust_excluded_48_2_s3 := false, fraud_or_coercion_48_2_s3_1 := true, years_since_knowledge_48_4 := 5, revocation_ground_49_2 := false }
def c5pExp08 : VwvfgOutput := { limitation_tolled_53 := true, revocation_49_permitted := false, service_effective_ymd := 20260604, va_legally_effective_43 := true, va_validity_code := 1, withdrawal_48_permitted := true }
theorem c5p_witness_08 : evalVwvfg c5pFix08 = c5pExp08 := by decide

-- C5P-09: VwVfG § 41(2) S. 3 Later Actual Receipt Overrides 4-Day Fiction (+9d = 2026-06-09)
def c5pFix09 : VwvfgInput := { is_administrative_act_35 := true, dispatch_mode_41 := 1, dispatch_year := 2026, dispatch_month := 5, dispatch_day := 31, actual_receipt_days_after_dispatch := 9, holiday_mask := 0, is_lawful := true, nullity_catalogue_44_2 := false, grave_manifest_defect_44_1 := false, is_beneficial_money_va_48_2 := false, trust_worthy_48_2 := false, trust_excluded_48_2_s3 := false, fraud_or_coercion_48_2_s3_1 := false, years_since_knowledge_48_4 := 0, revocation_ground_49_2 := false }
def c5pExp09 : VwvfgOutput := { limitation_tolled_53 := true, revocation_49_permitted := true, service_effective_ymd := 20260609, va_legally_effective_43 := true, va_validity_code := 2, withdrawal_48_permitted := false }
theorem c5p_witness_09 : evalVwvfg c5pFix09 = c5pExp09 := by decide

-- C5P-10: VwVfG § 44(2) Absolute Nullity Catalogue -> Void (Code 0), Ineffective (§ 43(3)), No Tolling (§ 53)
def c5pFix10 : VwvfgInput := { is_administrative_act_35 := true, dispatch_mode_41 := 2, dispatch_year := 2026, dispatch_month := 5, dispatch_day := 21, actual_receipt_days_after_dispatch := 0, holiday_mask := 1, is_lawful := false, nullity_catalogue_44_2 := true, grave_manifest_defect_44_1 := false, is_beneficial_money_va_48_2 := false, trust_worthy_48_2 := false, trust_excluded_48_2_s3 := false, fraud_or_coercion_48_2_s3_1 := false, years_since_knowledge_48_4 := 0, revocation_ground_49_2 := false }
def c5pExp10 : VwvfgOutput := { limitation_tolled_53 := false, revocation_49_permitted := false, service_effective_ymd := 20260605, va_legally_effective_43 := false, va_validity_code := 0, withdrawal_48_permitted := false }
theorem c5p_witness_10 : evalVwvfg c5pFix10 = c5pExp10 := by decide

-- C5P-11: VwVfG § 48(4) 1-Year Knowledge Expiry Blocks Non-Fraud Withdrawal
def c5pFix11 : VwvfgInput := { is_administrative_act_35 := true, dispatch_mode_41 := 0, dispatch_year := 2026, dispatch_month := 6, dispatch_day := 1, actual_receipt_days_after_dispatch := 0, holiday_mask := 0, is_lawful := false, nullity_catalogue_44_2 := false, grave_manifest_defect_44_1 := false, is_beneficial_money_va_48_2 := true, trust_worthy_48_2 := false, trust_excluded_48_2_s3 := true, fraud_or_coercion_48_2_s3_1 := false, years_since_knowledge_48_4 := 1, revocation_ground_49_2 := false }
def c5pExp11 : VwvfgOutput := { limitation_tolled_53 := true, revocation_49_permitted := false, service_effective_ymd := 20260605, va_legally_effective_43 := true, va_validity_code := 1, withdrawal_48_permitted := false }
theorem c5p_witness_11 : evalVwvfg c5pFix11 = c5pExp11 := by decide

-- C5P-12: VwVfG § 49(2) Lawful Beneficial Act Revocation Permitted within 1y with Statutory Ground
def c5pFix12 : VwvfgInput := { is_administrative_act_35 := true, dispatch_mode_41 := 1, dispatch_year := 2026, dispatch_month := 6, dispatch_day := 1, actual_receipt_days_after_dispatch := 0, holiday_mask := 0, is_lawful := true, nullity_catalogue_44_2 := false, grave_manifest_defect_44_1 := false, is_beneficial_money_va_48_2 := true, trust_worthy_48_2 := true, trust_excluded_48_2_s3 := false, fraud_or_coercion_48_2_s3_1 := false, years_since_knowledge_48_4 := 0, revocation_ground_49_2 := true }
def c5pExp12 : VwvfgOutput := { limitation_tolled_53 := true, revocation_49_permitted := true, service_effective_ymd := 20260605, va_legally_effective_43 := true, va_validity_code := 2, withdrawal_48_permitted := false }
theorem c5p_witness_12 : evalVwvfg c5pFix12 = c5pExp12 := by decide

-- C5P-13: VwGO §§ 40, 42, 74 Standard 1-Month Action Admissible in Bavaria (Fronleichnam Shift 2026-06-04->05)
def c5pFix13 : VwgoInput := { public_law_non_const_40 := true, special_court_assigned_40 := false, standing_42_2 := true, remedy_instruction_valid_58 := true, vorverfahren_completed_68 := true, vorverfahren_waived_68_1 := false, months_without_decision_75 := 0, sufficient_cause_75 := false, service_year := 2026, service_month := 5, service_day := 4, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 1, immediate_exec_kind_80_2 := 0, written_reason_80_3 := false, prior_agency_stay_denied_80_6 := false }
def c5pExp13 : VwgoOutput := { action_admissible := true, action_deadline_ymd := 20260605, deadline_months_58 := 1, filing_timely := true, interim_80_5_admissible := false, recourse_40_ok := true, suspensive_effect_80_1 := true, vorverfahren_satisfied := true }
theorem c5p_witness_13 : evalVwgo c5pFix13 = c5pExp13 := by decide

-- C5P-14: VwGO § 74 Same Filing in Berlin (No Fronleichnam -> Time-Barred on 2026-06-05)
def c5pFix14 : VwgoInput := { public_law_non_const_40 := true, special_court_assigned_40 := false, standing_42_2 := true, remedy_instruction_valid_58 := true, vorverfahren_completed_68 := true, vorverfahren_waived_68_1 := false, months_without_decision_75 := 0, sufficient_cause_75 := false, service_year := 2026, service_month := 5, service_day := 4, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 0, immediate_exec_kind_80_2 := 0, written_reason_80_3 := false, prior_agency_stay_denied_80_6 := false }
def c5pExp14 : VwgoOutput := { action_admissible := false, action_deadline_ymd := 20260604, deadline_months_58 := 1, filing_timely := false, interim_80_5_admissible := false, recourse_40_ok := true, suspensive_effect_80_1 := true, vorverfahren_satisfied := true }
theorem c5p_witness_14 : evalVwgo c5pFix14 = c5pExp14 := by decide

-- C5P-15: VwGO § 58(2) Missing/Defective Instruction Extends Deadline to 12 Months + § 80(3) Unreasoned Order Keeps Suspensive Effect
def c5pFix15 : VwgoInput := { public_law_non_const_40 := true, special_court_assigned_40 := false, standing_42_2 := true, remedy_instruction_valid_58 := false, vorverfahren_completed_68 := true, vorverfahren_waived_68_1 := false, months_without_decision_75 := 0, sufficient_cause_75 := false, service_year := 2026, service_month := 5, service_day := 4, filing_year := 2027, filing_month := 5, filing_day := 4, holiday_mask := 0, immediate_exec_kind_80_2 := 4, written_reason_80_3 := false, prior_agency_stay_denied_80_6 := false }
def c5pExp15 : VwgoOutput := { action_admissible := true, action_deadline_ymd := 20270504, deadline_months_58 := 12, filing_timely := true, interim_80_5_admissible := false, recourse_40_ok := true, suspensive_effect_80_1 := true, vorverfahren_satisfied := true }
theorem c5p_witness_15 : evalVwgo c5pFix15 = c5pExp15 := by decide

-- C5P-16: VwGO § 75 3-Month Untätigkeitsklage Bypasses § 68 Vorverfahren Requirement
def c5pFix16 : VwgoInput := { public_law_non_const_40 := true, special_court_assigned_40 := false, standing_42_2 := true, remedy_instruction_valid_58 := true, vorverfahren_completed_68 := false, vorverfahren_waived_68_1 := false, months_without_decision_75 := 3, sufficient_cause_75 := false, service_year := 2026, service_month := 5, service_day := 4, filing_year := 2026, filing_month := 9, filing_day := 1, holiday_mask := 0, immediate_exec_kind_80_2 := 0, written_reason_80_3 := false, prior_agency_stay_denied_80_6 := false }
def c5pExp16 : VwgoOutput := { action_admissible := true, action_deadline_ymd := 20260604, deadline_months_58 := 1, filing_timely := true, interim_80_5_admissible := false, recourse_40_ok := true, suspensive_effect_80_1 := true, vorverfahren_satisfied := true }
theorem c5p_witness_16 : evalVwgo c5pFix16 = c5pExp16 := by decide

-- C5P-17: VwGO § 80(2) Nr. 1 & § 80(6) Public Levy Bars § 80(5) Interim Relief Without Prior Agency Denial
def c5pFix17 : VwgoInput := { public_law_non_const_40 := true, special_court_assigned_40 := false, standing_42_2 := true, remedy_instruction_valid_58 := true, vorverfahren_completed_68 := false, vorverfahren_waived_68_1 := true, months_without_decision_75 := 0, sufficient_cause_75 := false, service_year := 2026, service_month := 5, service_day := 4, filing_year := 2026, filing_month := 5, filing_day := 20, holiday_mask := 0, immediate_exec_kind_80_2 := 1, written_reason_80_3 := false, prior_agency_stay_denied_80_6 := false }
def c5pExp17 : VwgoOutput := { action_admissible := true, action_deadline_ymd := 20260604, deadline_months_58 := 1, filing_timely := true, interim_80_5_admissible := false, recourse_40_ok := true, suspensive_effect_80_1 := false, vorverfahren_satisfied := true }
theorem c5p_witness_17 : evalVwgo c5pFix17 = c5pExp17 := by decide

-- C5P-18: VwGO § 80(2) Nr. 4 Reasoned Immediate Execution Lifts Suspensive Effect & Opens § 80(5) Relief
def c5pFix18 : VwgoInput := { public_law_non_const_40 := true, special_court_assigned_40 := false, standing_42_2 := true, remedy_instruction_valid_58 := true, vorverfahren_completed_68 := false, vorverfahren_waived_68_1 := true, months_without_decision_75 := 0, sufficient_cause_75 := false, service_year := 2026, service_month := 5, service_day := 4, filing_year := 2026, filing_month := 5, filing_day := 20, holiday_mask := 0, immediate_exec_kind_80_2 := 4, written_reason_80_3 := true, prior_agency_stay_denied_80_6 := false }
def c5pExp18 : VwgoOutput := { action_admissible := true, action_deadline_ymd := 20260604, deadline_months_58 := 1, filing_timely := true, interim_80_5_admissible := true, recourse_40_ok := true, suspensive_effect_80_1 := false, vorverfahren_satisfied := true }
theorem c5p_witness_18 : evalVwgo c5pFix18 = c5pExp18 := by decide

-- C5P-19: FamFG § 61(1) Exact €1,000.00 Boundary (Inadmissible without Leave) + § 26 Ex-Officio Regime
def c5pFix19 : FamfgInput := { is_family_dispute_113 := false, is_pecuniary_matter_61 := true, grievance_cents := 100000, leave_granted_61_2 := false, is_expedited_2w_63_2 := false, remedy_instruction_valid_17_2 := true, notice_year := 2026, notice_month := 5, notice_day := 4, filing_year := 2026, filing_month := 6, filing_day := 4, holiday_mask := 0, horty_pro_mask := 3, horty_con_mask := 1 }
def c5pExp19 : FamfgOutput := { complaint_admissible_61 := false, deadline_ymd := 20260604, ex_officio_investigation_26 := true, filing_timely_63 := true, horty_reinstatement_code := 0, reinstatement_no_fault_presumed_17_2 := false, zpo_regime_113 := false }
theorem c5p_witness_19 : evalFamfg c5pFix19 = c5pExp19 := by decide

-- C5P-20: FamFG § 61(1) €1,000.01 Cliff (Admissible) + § 63(2) 2-Week Expedited Bavaria Fronleichnam Shift + § 17(2) Presumption
def c5pFix20 : FamfgInput := { is_family_dispute_113 := false, is_pecuniary_matter_61 := true, grievance_cents := 100001, leave_granted_61_2 := false, is_expedited_2w_63_2 := true, remedy_instruction_valid_17_2 := false, notice_year := 2026, notice_month := 5, notice_day := 21, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 1, horty_pro_mask := 7, horty_con_mask := 1 }
def c5pExp20 : FamfgOutput := { complaint_admissible_61 := true, deadline_ymd := 20260605, ex_officio_investigation_26 := true, filing_timely_63 := true, horty_reinstatement_code := 0, reinstatement_no_fault_presumed_17_2 := true, zpo_regime_113 := false }
theorem c5p_witness_20 : evalFamfg c5pFix20 = c5pExp20 := by decide

-- C5P-21: FamFG § 63(2) 2-Week Expedited in Berlin (No Fronleichnam -> Late on 2026-06-05) + Horty Liable
def c5pFix21 : FamfgInput := { is_family_dispute_113 := false, is_pecuniary_matter_61 := true, grievance_cents := 250000, leave_granted_61_2 := false, is_expedited_2w_63_2 := true, remedy_instruction_valid_17_2 := true, notice_year := 2026, notice_month := 5, notice_day := 21, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 0, horty_pro_mask := 0, horty_con_mask := 8 }
def c5pExp21 : FamfgOutput := { complaint_admissible_61 := true, deadline_ymd := 20260604, ex_officio_investigation_26 := true, filing_timely_63 := false, horty_reinstatement_code := 1, reinstatement_no_fault_presumed_17_2 := false, zpo_regime_113 := false }
theorem c5p_witness_21 : evalFamfg c5pFix21 = c5pExp21 := by decide

-- C5P-22: FamFG § 113 Matrimonial/Family Dispute Switches to ZPO Regime + Non-Pecuniary Always Admissible
def c5pFix22 : FamfgInput := { is_family_dispute_113 := true, is_pecuniary_matter_61 := false, grievance_cents := 0, leave_granted_61_2 := false, is_expedited_2w_63_2 := false, remedy_instruction_valid_17_2 := true, notice_year := 2026, notice_month := 5, notice_day := 4, filing_year := 2026, filing_month := 6, filing_day := 4, holiday_mask := 0, horty_pro_mask := 5, horty_con_mask := 2 }
def c5pExp22 : FamfgOutput := { complaint_admissible_61 := true, deadline_ymd := 20260604, ex_officio_investigation_26 := false, filing_timely_63 := true, horty_reinstatement_code := 0, reinstatement_no_fault_presumed_17_2 := false, zpo_regime_113 := true }
theorem c5p_witness_22 : evalFamfg c5pFix22 = c5pExp22 := by decide

-- C5P-23: FamFG § 61(2) Leave Granted Rescues Sub-€1,000 Pecuniary Complaint
def c5pFix23 : FamfgInput := { is_family_dispute_113 := false, is_pecuniary_matter_61 := true, grievance_cents := 40000, leave_granted_61_2 := true, is_expedited_2w_63_2 := false, remedy_instruction_valid_17_2 := true, notice_year := 2026, notice_month := 5, notice_day := 4, filing_year := 2026, filing_month := 6, filing_day := 5, holiday_mask := 1, horty_pro_mask := 1, horty_con_mask := 6 }
def c5pExp23 : FamfgOutput := { complaint_admissible_61 := true, deadline_ymd := 20260605, ex_officio_investigation_26 := true, filing_timely_63 := true, horty_reinstatement_code := 1, reinstatement_no_fault_presumed_17_2 := false, zpo_regime_113 := false }
theorem c5p_witness_23 : evalFamfg c5pFix23 = c5pExp23 := by decide

-- C5P-24: FamFG § 63(1) Weekend Shift (2026-07-04 Sat -> 2026-07-06 Mon) + Horty Contested Penumbra
def c5pFix24 : FamfgInput := { is_family_dispute_113 := true, is_pecuniary_matter_61 := true, grievance_cents := 300000, leave_granted_61_2 := false, is_expedited_2w_63_2 := false, remedy_instruction_valid_17_2 := true, notice_year := 2026, notice_month := 6, notice_day := 4, filing_year := 2026, filing_month := 7, filing_day := 6, holiday_mask := 0, horty_pro_mask := 0, horty_con_mask := 0 }
def c5pExp24 : FamfgOutput := { complaint_admissible_61 := true, deadline_ymd := 20260706, ex_officio_investigation_26 := false, filing_timely_63 := true, horty_reinstatement_code := 3, reinstatement_no_fault_presumed_17_2 := false, zpo_regime_113 := true }
theorem c5p_witness_24 : evalFamfg c5pFix24 = c5pExp24 := by decide

def verifyCluster5ProcWitnesses : Bool :=
  (evalZpo c5pFix01 == c5pExp01) &&
  (evalZpo c5pFix02 == c5pExp02) &&
  (evalZpo c5pFix03 == c5pExp03) &&
  (evalZpo c5pFix04 == c5pExp04) &&
  (evalZpo c5pFix05 == c5pExp05) &&
  (evalZpo c5pFix06 == c5pExp06) &&
  (evalVwvfg c5pFix07 == c5pExp07) &&
  (evalVwvfg c5pFix08 == c5pExp08) &&
  (evalVwvfg c5pFix09 == c5pExp09) &&
  (evalVwvfg c5pFix10 == c5pExp10) &&
  (evalVwvfg c5pFix11 == c5pExp11) &&
  (evalVwvfg c5pFix12 == c5pExp12) &&
  (evalVwgo c5pFix13 == c5pExp13) &&
  (evalVwgo c5pFix14 == c5pExp14) &&
  (evalVwgo c5pFix15 == c5pExp15) &&
  (evalVwgo c5pFix16 == c5pExp16) &&
  (evalVwgo c5pFix17 == c5pExp17) &&
  (evalVwgo c5pFix18 == c5pExp18) &&
  (evalFamfg c5pFix19 == c5pExp19) &&
  (evalFamfg c5pFix20 == c5pExp20) &&
  (evalFamfg c5pFix21 == c5pExp21) &&
  (evalFamfg c5pFix22 == c5pExp22) &&
  (evalFamfg c5pFix23 == c5pExp23) &&
  (evalFamfg c5pFix24 == c5pExp24)

theorem verifyCluster5ProcWitnesses_eq_true : verifyCluster5ProcWitnesses = true := by decide

end NormVM.Cluster5ProcWitnesses
