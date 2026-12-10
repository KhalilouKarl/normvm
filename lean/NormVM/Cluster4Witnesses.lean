-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.CapitalInsurance2026

namespace NormVM.Cluster4Witnesses

open NormVM.CapitalInsurance2026

def c4FixtureCount : Nat := 24

-- C4-01: CRR III Healthy 2026 Bank (55% floor non-binding, Pillar 1 & LE compliant)
def c4Fix01 : Crr3Input := { reporting_year := 2026, cet1_cents := 1000000000, at1_cents := 200000000, tier2_cents := 200000000, modelled_rwa_non_sme_cents := 10000000000, standardized_rwa_non_sme_cents := 15000000000, sme_qualifying_exposure_cents := 0, sme_risk_weight_bps := 10000, sme_eligible_art501 := false, extra_buffer_bps := 100, max_single_exposure_cents := 250000000, is_gsii_to_gsii_exposure := false, kwg_national_waiver_claimed := false, epistemic_mode := 1 }
def c4Exp01 : Crr3Output := { cet1_ratio_bps := 1000, deontic_strict_forbidden := false, effective_trea_cents := 10000000000, eu_primacy_preempted_kwg := false, floor_trea_cents := 8250000000, large_exposure_breach := false, mda_restriction_triggered := false, output_floor_binding := false, output_floor_bps := 5500, pillar1_compliant := true, sme_adj_rwa_cents := 0, sme_rwa_relief_cents := 0, tier1_ratio_bps := 1200, total_cap_ratio_bps := 1400 }
theorem c4_witness_01 : evalCrr3 c4Fix01 = c4Exp01 := by decide

-- C4-02: CRR III 2030 72.5% Output Floor + Art. 501 SME Factor + EU Primacy over KWG Waiver
def c4Fix02 : Crr3Input := { reporting_year := 2030, cet1_cents := 300000000, at1_cents := 100000000, tier2_cents := 100000000, modelled_rwa_non_sme_cents := 4000000000, standardized_rwa_non_sme_cents := 10000000000, sme_qualifying_exposure_cents := 400000000, sme_risk_weight_bps := 10000, sme_eligible_art501 := true, extra_buffer_bps := 100, max_single_exposure_cents := 120000000, is_gsii_to_gsii_exposure := false, kwg_national_waiver_claimed := true, epistemic_mode := 1 }
def c4Exp02 : Crr3Output := { cet1_ratio_bps := 401, deontic_strict_forbidden := true, effective_trea_cents := 7480531875, eu_primacy_preempted_kwg := true, floor_trea_cents := 7480531875, large_exposure_breach := true, mda_restriction_triggered := true, output_floor_binding := true, output_floor_bps := 7250, pillar1_compliant := false, sme_adj_rwa_cents := 317975000, sme_rwa_relief_cents := 82025000, tier1_ratio_bps := 534, total_cap_ratio_bps := 668 }
theorem c4_witness_02 : evalCrr3 c4Fix02 = c4Exp02 := by decide

-- C4-03: CRR III 2025 50% Output Floor Binding + MDA Buffer Breach while Pillar 1 Passes
def c4Fix03 : Crr3Input := { reporting_year := 2025, cet1_cents := 350000000, at1_cents := 150000000, tier2_cents := 150000000, modelled_rwa_non_sme_cents := 3000000000, standardized_rwa_non_sme_cents := 10000000000, sme_qualifying_exposure_cents := 0, sme_risk_weight_bps := 7500, sme_eligible_art501 := false, extra_buffer_bps := 100, max_single_exposure_cents := 100000000, is_gsii_to_gsii_exposure := false, kwg_national_waiver_claimed := false, epistemic_mode := 0 }
def c4Exp03 : Crr3Output := { cet1_ratio_bps := 700, deontic_strict_forbidden := false, effective_trea_cents := 5000000000, eu_primacy_preempted_kwg := false, floor_trea_cents := 5000000000, large_exposure_breach := false, mda_restriction_triggered := true, output_floor_binding := true, output_floor_bps := 5000, pillar1_compliant := true, sme_adj_rwa_cents := 0, sme_rwa_relief_cents := 0, tier1_ratio_bps := 1000, total_cap_ratio_bps := 1300 }
theorem c4_witness_03 : evalCrr3 c4Fix03 = c4Exp03 := by decide

-- C4-04: CRR III Art. 395(1) Exact 25.00% Tier-1 Large Exposure Boundary (Compliant)
def c4Fix04 : Crr3Input := { reporting_year := 2027, cet1_cents := 800000000, at1_cents := 200000000, tier2_cents := 200000000, modelled_rwa_non_sme_cents := 10000000000, standardized_rwa_non_sme_cents := 12000000000, sme_qualifying_exposure_cents := 250000000, sme_risk_weight_bps := 7500, sme_eligible_art501 := false, extra_buffer_bps := 50, max_single_exposure_cents := 250000000, is_gsii_to_gsii_exposure := false, kwg_national_waiver_claimed := true, epistemic_mode := 1 }
def c4Exp04 : Crr3Output := { cet1_ratio_bps := 785, deontic_strict_forbidden := false, effective_trea_cents := 10187500000, eu_primacy_preempted_kwg := false, floor_trea_cents := 7312500000, large_exposure_breach := false, mda_restriction_triggered := false, output_floor_binding := false, output_floor_bps := 6000, pillar1_compliant := true, sme_adj_rwa_cents := 187500000, sme_rwa_relief_cents := 0, tier1_ratio_bps := 981, total_cap_ratio_bps := 1177 }
theorem c4_witness_04 : evalCrr3 c4Fix04 = c4Exp04 := by decide

-- C4-05: CRR III Art. 395(1) G-SII 15% Large Exposure Cap Breach Preempts KWG Waiver
def c4Fix05 : Crr3Input := { reporting_year := 2028, cet1_cents := 800000000, at1_cents := 200000000, tier2_cents := 200000000, modelled_rwa_non_sme_cents := 8000000000, standardized_rwa_non_sme_cents := 10000000000, sme_qualifying_exposure_cents := 0, sme_risk_weight_bps := 10000, sme_eligible_art501 := false, extra_buffer_bps := 100, max_single_exposure_cents := 200000000, is_gsii_to_gsii_exposure := true, kwg_national_waiver_claimed := true, epistemic_mode := 0 }
def c4Exp05 : Crr3Output := { cet1_ratio_bps := 1000, deontic_strict_forbidden := true, effective_trea_cents := 8000000000, eu_primacy_preempted_kwg := true, floor_trea_cents := 6500000000, large_exposure_breach := true, mda_restriction_triggered := false, output_floor_binding := false, output_floor_bps := 6500, pillar1_compliant := true, sme_adj_rwa_cents := 0, sme_rwa_relief_cents := 0, tier1_ratio_bps := 1250, total_cap_ratio_bps := 1500 }
theorem c4_witness_05 : evalCrr3 c4Fix05 = c4Exp05 := by decide

-- C4-06: WpHG § 33(1) 3% Threshold Timely Notice (4d) & § 40 Issuer Publish (3d) Compliant
def c4Fix06 : WphgInput := { prev_voting_bps := 299, curr_voting_bps := 300, reported_voting_bps := 300, is_initial_admission_33_2 := false, notice_filed := true, notice_trading_days_since_knowledge := 4, issuer_publish_trading_days := 3, fault_tier := 0, cured_late := false, is_investment_advice_64 := true, is_retail_client := true, conflict_disclosed_63_2 := true, product_governance_ok_63_4 := true, suitability_assessed_64_3 := true, suitability_report_given_64_4 := true, org_and_dora_ict_ok_80_1 := true, annual_turnover_cents := 50000000000 }
def c4Exp06 : WphgOutput := { curr_band := 1, dividend_claims_preserved_44_1_s2 := true, extended_6m_suspension_44 := false, issuer_publish_timely_40 := true, max_corporate_fine_120_cents := 0, mifid_conduct_breach := false, notice_timely_33 := true, prev_band := 0, threshold_crossed_33 := true, voting_rights_suspended_44 := false }
theorem c4_witness_06 : evalWphg c4Fix06 = c4Exp06 := by decide

-- C4-07: WpHG § 33/§ 44 Late 10% Crossing with Gross Negligence -> Voting Loss + 6m Ext + 5% Fine Cap
def c4Fix07 : WphgInput := { prev_voting_bps := 950, curr_voting_bps := 1050, reported_voting_bps := 0, is_initial_admission_33_2 := false, notice_filed := false, notice_trading_days_since_knowledge := 5, issuer_publish_trading_days := 2, fault_tier := 2, cured_late := false, is_investment_advice_64 := false, is_retail_client := false, conflict_disclosed_63_2 := true, product_governance_ok_63_4 := true, suitability_assessed_64_3 := true, suitability_report_given_64_4 := true, org_and_dora_ict_ok_80_1 := true, annual_turnover_cents := 50000000000 }
def c4Exp07 : WphgOutput := { curr_band := 3, dividend_claims_preserved_44_1_s2 := false, extended_6m_suspension_44 := true, issuer_publish_timely_40 := true, max_corporate_fine_120_cents := 2500000000, mifid_conduct_breach := false, notice_timely_33 := false, prev_band := 2, threshold_crossed_33 := true, voting_rights_suspended_44 := true }
theorem c4_witness_07 : evalWphg c4Fix07 = c4Exp07 := by decide

-- C4-08: WpHG § 44(1) S. 4 Minor Deviation (<10% Same Band) Blocks 6-Month Extension
def c4Fix08 : WphgInput := { prev_voting_bps := 299, curr_voting_bps := 305, reported_voting_bps := 300, is_initial_admission_33_2 := false, notice_filed := true, notice_trading_days_since_knowledge := 5, issuer_publish_trading_days := 2, fault_tier := 2, cured_late := false, is_investment_advice_64 := true, is_retail_client := true, conflict_disclosed_63_2 := true, product_governance_ok_63_4 := true, suitability_assessed_64_3 := true, suitability_report_given_64_4 := true, org_and_dora_ict_ok_80_1 := true, annual_turnover_cents := 50000000000 }
def c4Exp08 : WphgOutput := { curr_band := 1, dividend_claims_preserved_44_1_s2 := false, extended_6m_suspension_44 := false, issuer_publish_timely_40 := true, max_corporate_fine_120_cents := 2500000000, mifid_conduct_breach := false, notice_timely_33 := false, prev_band := 0, threshold_crossed_33 := true, voting_rights_suspended_44 := true }
theorem c4_witness_08 : evalWphg c4Fix08 = c4Exp08 := by decide

-- C4-09: WpHG § 44(1) S. 2 Late Non-Intentional Cure Preserves Dividend Claims
def c4Fix09 : WphgInput := { prev_voting_bps := 2400, curr_voting_bps := 2600, reported_voting_bps := 2000, is_initial_admission_33_2 := false, notice_filed := true, notice_trading_days_since_knowledge := 6, issuer_publish_trading_days := 3, fault_tier := 2, cured_late := true, is_investment_advice_64 := false, is_retail_client := false, conflict_disclosed_63_2 := true, product_governance_ok_63_4 := true, suitability_assessed_64_3 := true, suitability_report_given_64_4 := true, org_and_dora_ict_ok_80_1 := true, annual_turnover_cents := 10000000000 }
def c4Exp09 : WphgOutput := { curr_band := 6, dividend_claims_preserved_44_1_s2 := true, extended_6m_suspension_44 := true, issuer_publish_timely_40 := true, max_corporate_fine_120_cents := 1000000000, mifid_conduct_breach := false, notice_timely_33 := false, prev_band := 5, threshold_crossed_33 := true, voting_rights_suspended_44 := false }
theorem c4_witness_09 : evalWphg c4Fix09 = c4Exp09 := by decide

-- C4-10: WpHG §§ 64(4)/80(1)/120 Retail Suitability Report Omission + DORA ICT Breach -> €10M Floor
def c4Fix10 : WphgInput := { prev_voting_bps := 100, curr_voting_bps := 150, reported_voting_bps := 150, is_initial_admission_33_2 := false, notice_filed := false, notice_trading_days_since_knowledge := 0, issuer_publish_trading_days := 0, fault_tier := 3, cured_late := false, is_investment_advice_64 := true, is_retail_client := true, conflict_disclosed_63_2 := true, product_governance_ok_63_4 := true, suitability_assessed_64_3 := true, suitability_report_given_64_4 := false, org_and_dora_ict_ok_80_1 := false, annual_turnover_cents := 5000000000 }
def c4Exp10 : WphgOutput := { curr_band := 0, dividend_claims_preserved_44_1_s2 := true, extended_6m_suspension_44 := false, issuer_publish_timely_40 := true, max_corporate_fine_120_cents := 1000000000, mifid_conduct_breach := true, notice_timely_33 := true, prev_band := 0, threshold_crossed_33 := false, voting_rights_suspended_44 := false }
theorem c4_witness_10 : evalWphg c4Fix10 = c4Exp10 := by decide

-- C4-11: KAGB § 2(4) S. 2 Nr. 2 lit. b Exact €500M Unleveraged 5y Lock-Up -> § 44 Registration Only
def c4Fix11 : KagbInput := { is_collective_investment_1_1 := true, is_ogaw_1_2 := false, is_spezial_aif_only := true, is_open_ended_publikums_aif := false, uses_leverage := false, redemption_lockup_years := 5, aum_incl_leverage_cents := 50000000000, opted_into_full_kagb := false, has_kagb20_license := false, has_kagb44_registration := true, risk_diversified_214 := false, fair_value_determinable_285 := true, leverage_bps := 0, max_permitted_leverage_bps := 0 }
def c4Exp11 : KagbOutput := { active_threshold_cents := 50000000000, asset_valuation_breach_285 := false, authorization_breach := false, full_license_20_required := false, kagb_regime_code := 1, leverage_limit_breach := false, registration_44_only := true, risk_diversification_breach_214 := false }
theorem c4_witness_11 : evalKagb c4Fix11 = c4Exp11 := by decide

-- C4-12: KAGB § 2(4) +1 Cent Cliff (€500,000,000.01) -> Full § 20 BaFin License Required
def c4Fix12 : KagbInput := { is_collective_investment_1_1 := true, is_ogaw_1_2 := false, is_spezial_aif_only := true, is_open_ended_publikums_aif := false, uses_leverage := false, redemption_lockup_years := 5, aum_incl_leverage_cents := 50000000001, opted_into_full_kagb := false, has_kagb20_license := false, has_kagb44_registration := true, risk_diversified_214 := false, fair_value_determinable_285 := true, leverage_bps := 0, max_permitted_leverage_bps := 0 }
def c4Exp12 : KagbOutput := { active_threshold_cents := 50000000000, asset_valuation_breach_285 := false, authorization_breach := true, full_license_20_required := true, kagb_regime_code := 2, leverage_limit_breach := false, registration_44_only := false, risk_diversification_breach_214 := false }
theorem c4_witness_12 : evalKagb c4Fix12 = c4Exp12 := by decide

-- C4-13: KAGB § 2(4) Leveraged Spezial-AIF > €100M Cliff + Leverage Cap Breach
def c4Fix13 : KagbInput := { is_collective_investment_1_1 := true, is_ogaw_1_2 := false, is_spezial_aif_only := true, is_open_ended_publikums_aif := false, uses_leverage := true, redemption_lockup_years := 10, aum_incl_leverage_cents := 10000000001, opted_into_full_kagb := false, has_kagb20_license := false, has_kagb44_registration := true, risk_diversified_214 := true, fair_value_determinable_285 := true, leverage_bps := 30000, max_permitted_leverage_bps := 25000 }
def c4Exp13 : KagbOutput := { active_threshold_cents := 10000000000, asset_valuation_breach_285 := false, authorization_breach := true, full_license_20_required := true, kagb_regime_code := 2, leverage_limit_breach := true, registration_44_only := false, risk_diversification_breach_214 := false }
theorem c4_witness_13 : evalKagb c4Fix13 = c4Exp13 := by decide

-- C4-14: KAGB §§ 20, 214, 285 Open Publikums-AIF Failing Risikomischung & Verkehrswert Gate
def c4Fix14 : KagbInput := { is_collective_investment_1_1 := true, is_ogaw_1_2 := false, is_spezial_aif_only := false, is_open_ended_publikums_aif := true, uses_leverage := false, redemption_lockup_years := 0, aum_incl_leverage_cents := 5000000000, opted_into_full_kagb := false, has_kagb20_license := true, has_kagb44_registration := false, risk_diversified_214 := false, fair_value_determinable_285 := false, leverage_bps := 0, max_permitted_leverage_bps := 10000 }
def c4Exp14 : KagbOutput := { active_threshold_cents := 0, asset_valuation_breach_285 := true, authorization_breach := false, full_license_20_required := true, kagb_regime_code := 2, leverage_limit_breach := false, registration_44_only := false, risk_diversification_breach_214 := true }
theorem c4_witness_14 : evalKagb c4Fix14 = c4Exp14 := by decide

-- C4-15: VAG § 89 Solvent Insurer (140% SCR, 300% MCR, Level 0)
def c4Fix15 : VagInput := { basic_own_funds_cents := 300000000, ancillary_own_funds_approved_cents := 50000000, scr_cents := 250000000, mcr_cents := 100000000, threatened_breach_3m := false, eiopa_adverse_situation_134_4 := false, detect_year := 2026, detect_month := 5, detect_day := 4, holiday_mask := 0, bafin_notified_immediately := true }
def c4Exp15 : VagOutput := { immediate_notify_breach := false, intervention_level := 0, mcr_covered := true, mcr_ratio_bps := 30000, plan_due_ymd := 20260504, plan_submission_months := 0, restore_deadline_months := 0, scr_covered := true, scr_ratio_bps := 14000, total_own_funds_cents := 350000000 }
theorem c4_witness_15 : evalVag c4Fix15 = c4Exp15 := by decide

-- C4-16: VAG § 134 SCR Breach (96%) + EIOPA Adverse Situation (84m) + Weekend Shift 2026-07-04->06
def c4Fix16 : VagInput := { basic_own_funds_cents := 200000000, ancillary_own_funds_approved_cents := 40000000, scr_cents := 250000000, mcr_cents := 100000000, threatened_breach_3m := false, eiopa_adverse_situation_134_4 := true, detect_year := 2026, detect_month := 5, detect_day := 4, holiday_mask := 0, bafin_notified_immediately := true }
def c4Exp16 : VagOutput := { immediate_notify_breach := false, intervention_level := 2, mcr_covered := true, mcr_ratio_bps := 20000, plan_due_ymd := 20260706, plan_submission_months := 2, restore_deadline_months := 84, scr_covered := false, scr_ratio_bps := 9600, total_own_funds_cents := 240000000 }
theorem c4_witness_16 : evalVag c4Fix16 = c4Exp16 := by decide

-- C4-17: VAG § 89(1) S. 2 Ancillary Own-Funds Trap (SCR Covered, MCR Breached) + Bavaria Fronleichnam
def c4Fix17 : VagInput := { basic_own_funds_cents := 90000000, ancillary_own_funds_approved_cents := 200000000, scr_cents := 250000000, mcr_cents := 100000000, threatened_breach_3m := false, eiopa_adverse_situation_134_4 := false, detect_year := 2026, detect_month := 5, detect_day := 4, holiday_mask := 1, bafin_notified_immediately := true }
def c4Exp17 : VagOutput := { immediate_notify_breach := false, intervention_level := 3, mcr_covered := false, mcr_ratio_bps := 9000, plan_due_ymd := 20260605, plan_submission_months := 1, restore_deadline_months := 3, scr_covered := true, scr_ratio_bps := 11600, total_own_funds_cents := 290000000 }
theorem c4_witness_17 : evalVag c4Fix17 = c4Exp17 := by decide

-- C4-18: VAG § 134(1) Threatened 3-Month Breach without Immediate BaFin Notice (Level 1)
def c4Fix18 : VagInput := { basic_own_funds_cents := 260000000, ancillary_own_funds_approved_cents := 0, scr_cents := 250000000, mcr_cents := 100000000, threatened_breach_3m := true, eiopa_adverse_situation_134_4 := false, detect_year := 2026, detect_month := 5, detect_day := 4, holiday_mask := 0, bafin_notified_immediately := false }
def c4Exp18 : VagOutput := { immediate_notify_breach := true, intervention_level := 1, mcr_covered := true, mcr_ratio_bps := 26000, plan_due_ymd := 20260504, plan_submission_months := 0, restore_deadline_months := 0, scr_covered := true, scr_ratio_bps := 10400, total_own_funds_cents := 260000000 }
theorem c4_witness_18 : evalVag c4Fix18 = c4Exp18 := by decide

-- C4-19: VVG §§ 19(2), 21(2) Gross Negligence Causal Disclosure Breach -> Rescission & €0 Payout
def c4Fix19 : VvgInput := { claim_cents := 10000000, disclosure_breach_19 := true, disclosure_fault_tier := 2, textform_warning_19_5 := true, insurer_knew_fact_19_5 := false, would_contract_other_terms_19_4 := false, disclosure_breach_causal_21_2 := true, years_since_contract_21_3 := 2, obligation_breach_28 := false, obligation_fault_tier := 0, obligation_causal_28_3 := false, post_claim_info_warning_28_4 := true, insured_event_fault_tier_81 := 0, gross_negligence_cut_bps := 5000, first_premium_unpaid_37 := false, first_premium_fault_37 := false, first_premium_warning_37_2 := false, subseq_dunning_valid_38_1 := false, subseq_grace_days_specified := 14, dunning_year := 2026, dunning_month := 5, dunning_day := 21, claim_year := 2026, claim_month := 6, claim_day := 1, subseq_unpaid_at_claim := false, holiday_mask_grace := 0, holiday_mask_cure := 0, horty_pro_mask := 1, horty_con_mask := 6 }
def c4Exp19 : VvgOutput := { cancel_cure_due_ymd := 20260706, cut_28_bps := 0, cut_81_bps := 0, disclosure_bars_payout := true, expiry_years_21_3 := 5, first_premium_bars_payout := false, grace_due_ymd := 20260604, horty_classification_code := 1, payout_cents := 0, remedy_19_code := 3, subseq_premium_bars_payout := false, total_reduction_bps := 10000 }
theorem c4_witness_19 : evalVvg c4Fix19 = c4Exp19 := by decide

-- C4-20: VVG § 19(4) Contract Adjustment Downgrade + § 28(3) Non-Causal Escape -> 100% Payout
def c4Fix20 : VvgInput := { claim_cents := 10000000, disclosure_breach_19 := true, disclosure_fault_tier := 2, textform_warning_19_5 := true, insurer_knew_fact_19_5 := false, would_contract_other_terms_19_4 := true, disclosure_breach_causal_21_2 := true, years_since_contract_21_3 := 3, obligation_breach_28 := true, obligation_fault_tier := 2, obligation_causal_28_3 := false, post_claim_info_warning_28_4 := true, insured_event_fault_tier_81 := 1, gross_negligence_cut_bps := 5000, first_premium_unpaid_37 := false, first_premium_fault_37 := false, first_premium_warning_37_2 := false, subseq_dunning_valid_38_1 := false, subseq_grace_days_specified := 14, dunning_year := 2026, dunning_month := 5, dunning_day := 21, claim_year := 2026, claim_month := 6, claim_day := 1, subseq_unpaid_at_claim := false, holiday_mask_grace := 0, holiday_mask_cure := 0, horty_pro_mask := 5, horty_con_mask := 2 }
def c4Exp20 : VvgOutput := { cancel_cure_due_ymd := 20260706, cut_28_bps := 0, cut_81_bps := 0, disclosure_bars_payout := false, expiry_years_21_3 := 5, first_premium_bars_payout := false, grace_due_ymd := 20260604, horty_classification_code := 0, payout_cents := 10000000, remedy_19_code := 2, subseq_premium_bars_payout := false, total_reduction_bps := 0 }
theorem c4_witness_20 : evalVvg c4Fix20 = c4Exp20 := by decide

-- C4-21: VVG § 21(2)-(3) Fraud 10y Expiry Overrides Non-Causality + Horty Liable
def c4Fix21 : VvgInput := { claim_cents := 10000000, disclosure_breach_19 := true, disclosure_fault_tier := 4, textform_warning_19_5 := true, insurer_knew_fact_19_5 := false, would_contract_other_terms_19_4 := true, disclosure_breach_causal_21_2 := false, years_since_contract_21_3 := 9, obligation_breach_28 := false, obligation_fault_tier := 0, obligation_causal_28_3 := false, post_claim_info_warning_28_4 := true, insured_event_fault_tier_81 := 0, gross_negligence_cut_bps := 3000, first_premium_unpaid_37 := false, first_premium_fault_37 := false, first_premium_warning_37_2 := false, subseq_dunning_valid_38_1 := false, subseq_grace_days_specified := 14, dunning_year := 2026, dunning_month := 5, dunning_day := 21, claim_year := 2026, claim_month := 6, claim_day := 1, subseq_unpaid_at_claim := false, holiday_mask_grace := 0, holiday_mask_cure := 0, horty_pro_mask := 0, horty_con_mask := 8 }
def c4Exp21 : VvgOutput := { cancel_cure_due_ymd := 20260706, cut_28_bps := 0, cut_81_bps := 0, disclosure_bars_payout := true, expiry_years_21_3 := 10, first_premium_bars_payout := false, grace_due_ymd := 20260604, horty_classification_code := 1, payout_cents := 0, remedy_19_code := 3, subseq_premium_bars_payout := false, total_reduction_bps := 10000 }
theorem c4_witness_21 : evalVvg c4Fix21 = c4Exp21 := by decide

-- C4-22: VVG § 81(1) Intentional Causation -> €0 Payout even when § 19(5) Warning Missing
def c4Fix22 : VvgInput := { claim_cents := 10000000, disclosure_breach_19 := true, disclosure_fault_tier := 3, textform_warning_19_5 := false, insurer_knew_fact_19_5 := false, would_contract_other_terms_19_4 := false, disclosure_breach_causal_21_2 := true, years_since_contract_21_3 := 1, obligation_breach_28 := false, obligation_fault_tier := 0, obligation_causal_28_3 := false, post_claim_info_warning_28_4 := true, insured_event_fault_tier_81 := 3, gross_negligence_cut_bps := 4000, first_premium_unpaid_37 := false, first_premium_fault_37 := false, first_premium_warning_37_2 := false, subseq_dunning_valid_38_1 := false, subseq_grace_days_specified := 14, dunning_year := 2026, dunning_month := 5, dunning_day := 21, claim_year := 2026, claim_month := 6, claim_day := 1, subseq_unpaid_at_claim := false, holiday_mask_grace := 0, holiday_mask_cure := 0, horty_pro_mask := 0, horty_con_mask := 15 }
def c4Exp22 : VvgOutput := { cancel_cure_due_ymd := 20260706, cut_28_bps := 0, cut_81_bps := 10000, disclosure_bars_payout := false, expiry_years_21_3 := 10, first_premium_bars_payout := false, grace_due_ymd := 20260604, horty_classification_code := 1, payout_cents := 0, remedy_19_code := 0, subseq_premium_bars_payout := false, total_reduction_bps := 10000 }
theorem c4_witness_22 : evalVvg c4Fix22 = c4Exp22 := by decide

-- C4-23: VVG § 38 Berlin (No Fronleichnam): Grace Expires 2026-06-04 -> Claim 2026-06-05 Barred (€0)
def c4Fix23 : VvgInput := { claim_cents := 10000000, disclosure_breach_19 := false, disclosure_fault_tier := 0, textform_warning_19_5 := true, insurer_knew_fact_19_5 := false, would_contract_other_terms_19_4 := false, disclosure_breach_causal_21_2 := false, years_since_contract_21_3 := 1, obligation_breach_28 := false, obligation_fault_tier := 0, obligation_causal_28_3 := false, post_claim_info_warning_28_4 := true, insured_event_fault_tier_81 := 2, gross_negligence_cut_bps := 4000, first_premium_unpaid_37 := false, first_premium_fault_37 := false, first_premium_warning_37_2 := false, subseq_dunning_valid_38_1 := true, subseq_grace_days_specified := 14, dunning_year := 2026, dunning_month := 5, dunning_day := 21, claim_year := 2026, claim_month := 6, claim_day := 5, subseq_unpaid_at_claim := true, holiday_mask_grace := 0, holiday_mask_cure := 0, horty_pro_mask := 7, horty_con_mask := 1 }
def c4Exp23 : VvgOutput := { cancel_cure_due_ymd := 20260706, cut_28_bps := 0, cut_81_bps := 4000, disclosure_bars_payout := false, expiry_years_21_3 := 5, first_premium_bars_payout := false, grace_due_ymd := 20260604, horty_classification_code := 0, payout_cents := 0, remedy_19_code := 0, subseq_premium_bars_payout := true, total_reduction_bps := 10000 }
theorem c4_witness_23 : evalVvg c4Fix23 = c4Exp23 := by decide

-- C4-24: VVG § 38 Bavaria (Fronleichnam 2026-06-04): Grace Shifts -> 2026-06-05 Claim Survives (60% Payout)
def c4Fix24 : VvgInput := { claim_cents := 10000000, disclosure_breach_19 := false, disclosure_fault_tier := 0, textform_warning_19_5 := true, insurer_knew_fact_19_5 := false, would_contract_other_terms_19_4 := false, disclosure_breach_causal_21_2 := false, years_since_contract_21_3 := 1, obligation_breach_28 := false, obligation_fault_tier := 0, obligation_causal_28_3 := false, post_claim_info_warning_28_4 := true, insured_event_fault_tier_81 := 2, gross_negligence_cut_bps := 4000, first_premium_unpaid_37 := false, first_premium_fault_37 := false, first_premium_warning_37_2 := false, subseq_dunning_valid_38_1 := true, subseq_grace_days_specified := 14, dunning_year := 2026, dunning_month := 5, dunning_day := 21, claim_year := 2026, claim_month := 6, claim_day := 5, subseq_unpaid_at_claim := true, holiday_mask_grace := 1, holiday_mask_cure := 0, horty_pro_mask := 7, horty_con_mask := 1 }
def c4Exp24 : VvgOutput := { cancel_cure_due_ymd := 20260706, cut_28_bps := 0, cut_81_bps := 4000, disclosure_bars_payout := false, expiry_years_21_3 := 5, first_premium_bars_payout := false, grace_due_ymd := 20260605, horty_classification_code := 0, payout_cents := 6000000, remedy_19_code := 0, subseq_premium_bars_payout := false, total_reduction_bps := 4000 }
theorem c4_witness_24 : evalVvg c4Fix24 = c4Exp24 := by decide

def verifyCluster4Witnesses : Bool :=
  (evalCrr3 c4Fix01 == c4Exp01) &&
  (evalCrr3 c4Fix02 == c4Exp02) &&
  (evalCrr3 c4Fix03 == c4Exp03) &&
  (evalCrr3 c4Fix04 == c4Exp04) &&
  (evalCrr3 c4Fix05 == c4Exp05) &&
  (evalWphg c4Fix06 == c4Exp06) &&
  (evalWphg c4Fix07 == c4Exp07) &&
  (evalWphg c4Fix08 == c4Exp08) &&
  (evalWphg c4Fix09 == c4Exp09) &&
  (evalWphg c4Fix10 == c4Exp10) &&
  (evalKagb c4Fix11 == c4Exp11) &&
  (evalKagb c4Fix12 == c4Exp12) &&
  (evalKagb c4Fix13 == c4Exp13) &&
  (evalKagb c4Fix14 == c4Exp14) &&
  (evalVag c4Fix15 == c4Exp15) &&
  (evalVag c4Fix16 == c4Exp16) &&
  (evalVag c4Fix17 == c4Exp17) &&
  (evalVag c4Fix18 == c4Exp18) &&
  (evalVvg c4Fix19 == c4Exp19) &&
  (evalVvg c4Fix20 == c4Exp20) &&
  (evalVvg c4Fix21 == c4Exp21) &&
  (evalVvg c4Fix22 == c4Exp22) &&
  (evalVvg c4Fix23 == c4Exp23) &&
  (evalVvg c4Fix24 == c4Exp24)

theorem verifyCluster4Witnesses_eq_true : verifyCluster4Witnesses = true := by decide

end NormVM.Cluster4Witnesses
