-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DirectorInsolvency2026

namespace NormVM.Cluster1Witnesses

open NormVM.DirectorInsolvency2026

set_option maxRecDepth 4096

def c1FixtureCount : Nat := 24

-- C1-01: C1-CE-1 Day-10 Illiquid Omission Gap (Unfiled, SV Contested Bridge, AO Shielded)
def c1Fix01 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval01 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 8
    double_bind_corners_count := 24
    tax_shield_corners_count := 16
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth01 : SurvivalPlanOutput :=
  { found := true
    action_mask := 5
    total_cost_cents := 600000
    safe_corners_before := 8
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_01_eval_valid : evalDirectorInsolvency2026 c1Fix01 = c1ExpEval01 := by
  decide

theorem c1_fix_01_synth_valid : synthesizeSurvivalPlanC1 c1Fix01 = c1ExpSynth01 := by
  decide

-- C1-02: C1-CE-1 Day-22 Unconditional Double-Bind (Late Filed=False, Section 15b(3) Defeat)
def c1Fix02 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 22
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval02 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := -1
    filing_margin_days_shifted := -1
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 0
    double_bind_corners_count := 32
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := true
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 3
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth02 : SurvivalPlanOutput :=
  { found := true
    action_mask := 3
    total_cost_cents := 800000
    safe_corners_before := 0
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_02_eval_valid : evalDirectorInsolvency2026 c1Fix02 = c1ExpEval02 := by
  decide

theorem c1_fix_02_synth_valid : synthesizeSurvivalPlanC1 c1Fix02 = c1ExpSynth02 := by
  decide

-- C1-03: C1-CE-2 Exact 9.9999% Safe Liquidity Boundary (1 Cent Above 10% Trigger)
def c1Fix03 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 9000001
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval03 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 999999
    liquidity_gap_bps := 999
    gap_ge_10pct := false
    liquidity_margin_cents := 0
    illiquid_17 := false
    over_indebted_19 := false
    insolvency_occurred := false
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 0
    raw_deadline_ymd := 20260514
    shifted_deadline_ymd := 20260514
    bgb193_shift_days := 0
    filing_margin_days_strict := 0
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 32
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := true
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth03 : SurvivalPlanOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_03_eval_valid : evalDirectorInsolvency2026 c1Fix03 = c1ExpEval03 := by
  decide

theorem c1_fix_03_synth_valid : synthesizeSurvivalPlanC1 c1Fix03 = c1ExpSynth03 := by
  decide

-- C1-04: C1-CE-2 Exact 10.0000% Illiquid 1-Cent Cliff Trigger
def c1Fix04 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 9000000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval04 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1000000
    liquidity_gap_bps := 1000
    gap_ge_10pct := true
    liquidity_margin_cents := -1
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 8
    double_bind_corners_count := 24
    tax_shield_corners_count := 16
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth04 : SurvivalPlanOutput :=
  { found := true
    action_mask := 5
    total_cost_cents := 600000
    safe_corners_before := 8
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_04_eval_valid : evalDirectorInsolvency2026 c1Fix04 = c1ExpEval04 := by
  decide

theorem c1_fix_04_synth_valid : synthesizeSurvivalPlanC1 c1Fix04 = c1ExpSynth04 := by
  decide

-- C1-05: C1-CE-2 Zahlungsstockung Duration Boundary (Exactly 21 Days Safe)
def c1Fix05 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 21
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval05 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := false
    over_indebted_19 := false
    insolvency_occurred := false
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 0
    raw_deadline_ymd := 20260514
    shifted_deadline_ymd := 20260514
    bgb193_shift_days := 0
    filing_margin_days_strict := 0
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 32
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := true
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth05 : SurvivalPlanOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_05_eval_valid : evalDirectorInsolvency2026 c1Fix05 = c1ExpEval05 := by
  decide

theorem c1_fix_05_synth_valid : synthesizeSurvivalPlanC1 c1Fix05 = c1ExpSynth05 := by
  decide

-- C1-06: C1-CE-2 Day-22 Insolvency Trigger + Bavaria Fronleichnam 2026-06-04 Shift (+1d)
def c1Fix06 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 22
    holiday_mask := 1
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval06 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260605
    bgb193_shift_days := 1
    filing_margin_days_strict := -1
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 4
    double_bind_corners_count := 28
    tax_shield_corners_count := 8
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 2
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth06 : SurvivalPlanOutput :=
  { found := true
    action_mask := 3
    total_cost_cents := 800000
    safe_corners_before := 4
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_06_eval_valid : evalDirectorInsolvency2026 c1Fix06 = c1ExpEval06 := by
  decide

theorem c1_fix_06_synth_valid : synthesizeSurvivalPlanC1 c1Fix06 = c1ExpSynth06 := by
  decide

-- C1-07: C1-CE-2 Same Deadline Date 2026-06-04 in Berlin (No Holiday Shift, Shift=0)
def c1Fix07 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 22
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval07 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := -1
    filing_margin_days_shifted := -1
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 0
    double_bind_corners_count := 32
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := true
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 3
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth07 : SurvivalPlanOutput :=
  { found := true
    action_mask := 3
    total_cost_cents := 800000
    safe_corners_before := 0
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_07_eval_valid : evalDirectorInsolvency2026 c1Fix07 = c1ExpEval07 := by
  decide

theorem c1_fix_07_synth_valid : synthesizeSurvivalPlanC1 c1Fix07 = c1ExpSynth07 := by
  decide

-- C1-08: Over-Indebtedness (§ 19) Without Illiquidity -> 42-Day Filing Limit
def c1Fix08 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 9500000
    liquidity_gap_duration_days := 25
    assets_cents := 30000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := false
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 30
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval08 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 500000
    liquidity_gap_bps := 500
    gap_ge_10pct := false
    liquidity_margin_cents := 499999
    illiquid_17 := false
    over_indebted_19 := true
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 42
    raw_deadline_ymd := 20260625
    shifted_deadline_ymd := 20260625
    bgb193_shift_days := 0
    filing_margin_days_strict := 12
    filing_margin_days_shifted := 12
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 8
    double_bind_corners_count := 24
    tax_shield_corners_count := 16
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth08 : SurvivalPlanOutput :=
  { found := true
    action_mask := 5
    total_cost_cents := 600000
    safe_corners_before := 8
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_08_eval_valid : evalDirectorInsolvency2026 c1Fix08 = c1ExpEval08 := by
  decide

theorem c1_fix_08_synth_valid : synthesizeSurvivalPlanC1 c1Fix08 = c1ExpSynth08 := by
  decide

-- C1-09: Qualified § 39(2) Subordination Rescues § 19 Over-Indebtedness (0 Insolvencies)
def c1Fix09 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 9500000
    liquidity_gap_duration_days := 25
    assets_cents := 30000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 15000000
    fortfuehrungsprognose_positive := false
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval09 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 500000
    liquidity_gap_bps := 500
    gap_ge_10pct := false
    liquidity_margin_cents := 499999
    illiquid_17 := false
    over_indebted_19 := false
    insolvency_occurred := false
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 0
    raw_deadline_ymd := 20260514
    shifted_deadline_ymd := 20260514
    bgb193_shift_days := 0
    filing_margin_days_strict := 0
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 32
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := true
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth09 : SurvivalPlanOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_09_eval_valid : evalDirectorInsolvency2026 c1Fix09 = c1ExpEval09 := by
  decide

theorem c1_fix_09_synth_valid : synthesizeSurvivalPlanC1 c1Fix09 = c1ExpSynth09 := by
  decide

-- C1-10: Illiquidity 21d Strictly Dominates Over-Indebtedness 42d When Both Trigger
def c1Fix10 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 30000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := false
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 25
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval10 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := true
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := -4
    filing_margin_days_shifted := -4
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 0
    double_bind_corners_count := 32
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := true
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 3
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth10 : SurvivalPlanOutput :=
  { found := true
    action_mask := 3
    total_cost_cents := 800000
    safe_corners_before := 0
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_10_eval_valid : evalDirectorInsolvency2026 c1Fix10 = c1ExpEval10 := by
  decide

theorem c1_fix_10_synth_valid : synthesizeSurvivalPlanC1 c1Fix10 = c1ExpSynth10 := by
  decide

-- C1-11: C1-CE-3 Day-22 Minimum Ambiguity-Immune Survival Plan (Pet + Admin + 266a(6) -> 32/32)
def c1Fix11 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 22
    holiday_mask := 0
    petition_filed := true
    provisional_admin_appointed := true
    provisional_admin_consent := true
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := true
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval11 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := -1
    filing_margin_days_shifted := -1
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := true
    safe_corners_sv_count := 32
    double_bind_corners_count := 0
    tax_shield_corners_count := 32
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := true
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth11 : SurvivalPlanOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_11_eval_valid : evalDirectorInsolvency2026 c1Fix11 = c1ExpEval11 := by
  decide

theorem c1_fix_11_synth_valid : synthesizeSurvivalPlanC1 c1Fix11 = c1ExpSynth11 := by
  decide

-- C1-12: CTD #3 Standalone § 266a(6) Written Self-Disclosure Neutralizes SV Obligation (Day 10 + Pet)
def c1Fix12 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := true
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := true
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval12 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := true
    safe_corners_sv_count := 32
    double_bind_corners_count := 0
    tax_shield_corners_count := 32
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := true
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 0
    horty_sorgfalt_delta_cost := 0
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth12 : SurvivalPlanOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_12_eval_valid : evalDirectorInsolvency2026 c1Fix12 = c1ExpEval12 := by
  decide

theorem c1_fix_12_synth_valid : synthesizeSurvivalPlanC1 c1Fix12 = c1ExpSynth12 := by
  decide

-- C1-13: C1-CE-4 Upstream Cash-Pool 1-Cent Stammkapital Breach + Defeated Charter Waiver (LayerC)
def c1Fix13 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 9500000
    liquidity_gap_duration_days := 25
    assets_cents := 60000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 3000000
    upstream_payment_cents := 500001
    upstream_adequate_consideration := false
    charter_authorizes_upstream := true
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval13 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 500000
    liquidity_gap_bps := 500
    gap_ge_10pct := false
    liquidity_margin_cents := 499999
    illiquid_17 := false
    over_indebted_19 := false
    insolvency_occurred := false
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := true
    stammkapital_margin_cents := -1
    half_capital_margin_cents := 3500000
    base_limit_days := 0
    raw_deadline_ymd := 20260514
    shifted_deadline_ymd := 20260514
    bgb193_shift_days := 0
    filing_margin_days_strict := 0
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := true
    ctd_266a6_active := false
    safe_corners_sv_count := 16
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 16
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := true
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 2
    horty_criminal_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth13 : SurvivalPlanOutput :=
  { found := true
    action_mask := 8
    total_cost_cents := 50000
    safe_corners_before := 16
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_13_eval_valid : evalDirectorInsolvency2026 c1Fix13 = c1ExpEval13 := by
  decide

theorem c1_fix_13_synth_valid : synthesizeSurvivalPlanC1 c1Fix13 = c1ExpSynth13 := by
  decide

-- C1-14: HGB § 268(3) Uncovered Negative Equity Deficit Implies GmbHG § 49(3) Half-Capital Loss
def c1Fix14 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 9500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := -1
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval14 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 500000
    liquidity_gap_bps := 500
    gap_ge_10pct := false
    liquidity_margin_cents := 499999
    illiquid_17 := false
    over_indebted_19 := false
    insolvency_occurred := false
    hgb_268_3_uncovered_deficit := true
    gmbhg_49_3_half_capital_loss := true
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := -2500001
    half_capital_margin_cents := -2500002
    base_limit_days := 0
    raw_deadline_ymd := 20260514
    shifted_deadline_ymd := 20260514
    bgb193_shift_days := 0
    filing_margin_days_strict := 0
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 32
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := true
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth14 : SurvivalPlanOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_14_eval_valid : evalDirectorInsolvency2026 c1Fix14 = c1ExpEval14 := by
  decide

theorem c1_fix_14_synth_valid : synthesizeSurvivalPlanC1 c1Fix14 = c1ExpSynth14 := by
  decide

-- C1-15: Bitemporal #14 Pre-SanInsFoG Regime (2019-06-15): GmbHG § 64 a.F. + BGH II ZR 48/06, No § 15b(8)
def c1Fix15 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := true
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20190615
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval15 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := true
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 0
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth15 : SurvivalPlanOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    double_bind_corners_after := 0
    universally_safe_after := false }

theorem c1_fix_15_eval_valid : evalDirectorInsolvency2026 c1Fix15 = c1ExpEval15 := by
  decide

theorem c1_fix_15_synth_valid : synthesizeSurvivalPlanC1 c1Fix15 = c1ExpSynth15 := by
  decide

-- C1-16: Layer-B Isolation (enable_layer_b=false): Strict Layer-A Only Under Literal Statute
def c1Fix16 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := true
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := false
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval16 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 0
    double_bind_corners_count := 32
    tax_shield_corners_count := 32
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := true
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth16 : SurvivalPlanOutput :=
  { found := true
    action_mask := 4
    total_cost_cents := 100000
    safe_corners_before := 0
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_16_eval_valid : evalDirectorInsolvency2026 c1Fix16 = c1ExpEval16 := by
  decide

theorem c1_fix_16_synth_valid : synthesizeSurvivalPlanC1 c1Fix16 = c1ExpSynth16 := by
  decide

-- C1-17: ZPO NonLiquet Burden Failure: Unproven MissingFact Sorgfalt Denies § 15b(2) Privilege
def c1Fix17 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 0
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 1
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval17 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 0
    double_bind_corners_count := 32
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := true
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 3
    horty_criminal_cls := 3
    missing_evidence_mask := 1
    missing_evidence_count := 1 }

def c1ExpSynth17 : SurvivalPlanOutput :=
  { found := true
    action_mask := 4
    total_cost_cents := 100000
    safe_corners_before := 0
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_17_eval_valid : evalDirectorInsolvency2026 c1Fix17 = c1ExpEval17 := by
  decide

theorem c1_fix_17_synth_valid : synthesizeSurvivalPlanC1 c1Fix17 = c1ExpSynth17 := by
  decide

-- C1-18: Advisory Mode vs ZPO: Same MissingFact Sorgfalt Logged in Checklist + Advisory Difference
def c1Fix18 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 0
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 0
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 1
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval18 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 8
    double_bind_corners_count := 24
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 3
    horty_criminal_cls := 3
    missing_evidence_mask := 1
    missing_evidence_count := 1 }

def c1ExpSynth18 : SurvivalPlanOutput :=
  { found := true
    action_mask := 4
    total_cost_cents := 100000
    safe_corners_before := 8
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_18_eval_valid : evalDirectorInsolvency2026 c1Fix18 = c1ExpEval18 := by
  decide

theorem c1_fix_18_synth_valid : synthesizeSurvivalPlanC1 c1Fix18 = c1ExpSynth18 := by
  decide

-- C1-19: ZPO NonLiquet MissingFact § 266a(6) Disclosure Fails Criminal Cure
def c1Fix19 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := true
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 1
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval19 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 8
    double_bind_corners_count := 24
    tax_shield_corners_count := 16
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 2
    missing_evidence_count := 1 }

def c1ExpSynth19 : SurvivalPlanOutput :=
  { found := true
    action_mask := 5
    total_cost_cents := 600000
    safe_corners_before := 8
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_19_eval_valid : evalDirectorInsolvency2026 c1Fix19 = c1ExpEval19 := by
  decide

theorem c1_fix_19_synth_valid : synthesizeSurvivalPlanC1 c1Fix19 = c1ExpSynth19 := by
  decide

-- C1-20: ZPO Proven Binding Creditor Deferral (Stundung) Cures § 17 Illiquidity
def c1Fix20 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 3 }

def c1ExpEval20 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := false
    over_indebted_19 := false
    insolvency_occurred := false
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 0
    raw_deadline_ymd := 20260514
    shifted_deadline_ymd := 20260514
    bgb193_shift_days := 0
    filing_margin_days_strict := 0
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 32
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := true
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 1
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth20 : SurvivalPlanOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_20_eval_valid : evalDirectorInsolvency2026 c1Fix20 = c1ExpEval20 := by
  decide

theorem c1_fix_20_synth_valid : synthesizeSurvivalPlanC1 c1Fix20 = c1ExpSynth20 := by
  decide

-- C1-21: C1-CE-5 Horty Sorgfalt Precedent A_FORTIORI_SAFE Match (BGH II ZR 196/09)
def c1Fix21 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := true
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval21 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 16
    double_bind_corners_count := 16
    tax_shield_corners_count := 32
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := true
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 0
    horty_sorgfalt_delta_cost := 0
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth21 : SurvivalPlanOutput :=
  { found := true
    action_mask := 4
    total_cost_cents := 100000
    safe_corners_before := 16
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_21_eval_valid : evalDirectorInsolvency2026 c1Fix21 = c1ExpEval21 := by
  decide

theorem c1_fix_21_synth_valid : synthesizeSurvivalPlanC1 c1Fix21 = c1ExpSynth21 := by
  decide

-- C1-22: C1-CE-5 Horty Liable Precedent Match (Day 25 Unfiled + Uncertified Upstream)
def c1Fix22 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 100000
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 25
    holiday_mask := 0
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 0
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval22 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7400000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := -4
    filing_margin_days_shifted := -4
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 0
    double_bind_corners_count := 32
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 32
    universally_safe_all_32_corners := false
    sv_double_bind_strict := true
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := true
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 1
    horty_sorgfalt_delta_cost := 6
    horty_criminal_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth22 : SurvivalPlanOutput :=
  { found := true
    action_mask := 11
    total_cost_cents := 850000
    safe_corners_before := 0
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_22_eval_valid : evalDirectorInsolvency2026 c1Fix22 = c1ExpEval22 := by
  decide

theorem c1_fix_22_synth_valid : synthesizeSurvivalPlanC1 c1Fix22 = c1ExpSynth22 := by
  decide

-- C1-23: Saxony Buß- und Bettag 2026-11-18 § 193 Shift (Trig 2026-10-28 + 21d -> 2026-11-18 -> 11-19)
def c1Fix23 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 10
    trigger_day := 28
    days_since_insolvency := 22
    holiday_mask := 1
    petition_filed := false
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := false
    insolvency_opened_or_non_fault_rejection := true
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval23 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20261118
    shifted_deadline_ymd := 20261119
    bgb193_shift_days := 1
    filing_margin_days_strict := -1
    filing_margin_days_shifted := 0
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := false
    safe_corners_sv_count := 4
    double_bind_corners_count := 28
    tax_shield_corners_count := 8
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := true
    deontic_sv_strict_double_bind := true
    deontic_sv_possible_double_bind := true
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 3
    horty_sorgfalt_delta_cost := 2
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth23 : SurvivalPlanOutput :=
  { found := true
    action_mask := 3
    total_cost_cents := 800000
    safe_corners_before := 4
    safe_corners_after := 32
    double_bind_corners_after := 0
    universally_safe_after := true }

theorem c1_fix_23_eval_valid : evalDirectorInsolvency2026 c1Fix23 = c1ExpEval23 := by
  decide

theorem c1_fix_23_synth_valid : synthesizeSurvivalPlanC1 c1Fix23 = c1ExpSynth23 := by
  decide

-- C1-24: Fault Rejection § 15b(8) S. 3 (insolvency_opened=false): AO § 69 Tax Shield Fails Unremediated
def c1Fix24 : DirectorInsolvencyInput :=
  { due_obligations_cents := 10000000
    liquid_assets_3w_cents := 8500000
    liquidity_gap_duration_days := 25
    assets_cents := 50000000
    liabilities_cents := 40000000
    subordinated_loans_19_2_cents := 0
    fortfuehrungsprognose_positive := true
    share_capital_cents := 2500000
    equity_cents := 10000000
    upstream_payment_cents := 0
    upstream_adequate_consideration := false
    charter_authorizes_upstream := false
    trigger_year := 2026
    trigger_month := 5
    trigger_day := 14
    days_since_insolvency := 10
    holiday_mask := 0
    petition_filed := true
    provisional_admin_appointed := false
    provisional_admin_consent := false
    restructuring_measures_viable := true
    restructuring_plan_certified := false
    sv_contribution_due_cents := 2000000
    sv_due_date_contested := false
    tax_claim_due_cents := 1500000
    self_disclosure_266a6_filed := true
    insolvency_opened_or_non_fault_rejection := false
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true
    sorgfalt_epistemic := 3
    disclosure_266a6_epistemic := 3
    upstream_consideration_epistemic := 0
    creditor_deferral_epistemic := 0 }

def c1ExpEval24 : DirectorInsolvencyOutput :=
  { liquidity_gap_cents := 1500000
    liquidity_gap_bps := 1500
    gap_ge_10pct := true
    liquidity_margin_cents := -500001
    illiquid_17 := true
    over_indebted_19 := false
    insolvency_occurred := true
    hgb_268_3_uncovered_deficit := false
    gmbhg_49_3_half_capital_loss := false
    gmbhg_30_stammkapital_breach := false
    stammkapital_margin_cents := 7500000
    half_capital_margin_cents := 17500000
    base_limit_days := 21
    raw_deadline_ymd := 20260604
    shifted_deadline_ymd := 20260604
    bgb193_shift_days := 0
    filing_margin_days_strict := 11
    filing_margin_days_shifted := 11
    pre_saninsfog_regime := false
    charter_clause_defeated_by_statute := false
    ctd_266a6_active := true
    safe_corners_sv_count := 0
    double_bind_corners_count := 0
    tax_shield_corners_count := 0
    upstream_liable_corners_count := 0
    universally_safe_all_32_corners := false
    sv_double_bind_strict := false
    sv_double_bind_possible := false
    deontic_sv_strict_double_bind := false
    deontic_sv_possible_double_bind := false
    deontic_tax_shielded_strict := false
    deontic_upstream_forbidden_strict := false
    horty_illiquidity_cls := 3
    horty_sorgfalt_cls := 0
    horty_sorgfalt_delta_cost := 0
    horty_criminal_cls := 3
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c1ExpSynth24 : SurvivalPlanOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    double_bind_corners_after := 0
    universally_safe_after := false }

theorem c1_fix_24_eval_valid : evalDirectorInsolvency2026 c1Fix24 = c1ExpEval24 := by
  decide

theorem c1_fix_24_synth_valid : synthesizeSurvivalPlanC1 c1Fix24 = c1ExpSynth24 := by
  decide

-- C1-CE-1..C1-CE-5 Counterexample & Witness Theorems
theorem c1_ce_1_witness :
    (evalDirectorInsolvency2026 c1Fix01).safe_corners_sv_count = 8 ∧
    (evalDirectorInsolvency2026 c1Fix01).sv_double_bind_possible = true ∧
    (evalDirectorInsolvency2026 c1Fix01).deontic_sv_strict_double_bind = false ∧
    (evalDirectorInsolvency2026 c1Fix02).safe_corners_sv_count = 0 ∧
    (evalDirectorInsolvency2026 c1Fix02).sv_double_bind_strict = true ∧
    (evalDirectorInsolvency2026 c1Fix02).deontic_sv_strict_double_bind = true := by
  simp only [c1_fix_01_eval_valid, c1_fix_02_eval_valid]
  decide

theorem c1_ce_2_witness :
    (evalDirectorInsolvency2026 c1Fix03).gap_ge_10pct = false ∧
    (evalDirectorInsolvency2026 c1Fix03).liquidity_margin_cents = 0 ∧
    (evalDirectorInsolvency2026 c1Fix04).gap_ge_10pct = true ∧
    (evalDirectorInsolvency2026 c1Fix04).liquidity_margin_cents = -1 ∧
    (evalDirectorInsolvency2026 c1Fix05).illiquid_17 = false ∧
    (evalDirectorInsolvency2026 c1Fix06).bgb193_shift_days = 1 ∧
    (evalDirectorInsolvency2026 c1Fix06).shifted_deadline_ymd = 20260605 ∧
    (evalDirectorInsolvency2026 c1Fix07).bgb193_shift_days = 0 := by
  simp only [c1_fix_03_eval_valid, c1_fix_04_eval_valid, c1_fix_05_eval_valid, c1_fix_06_eval_valid, c1_fix_07_eval_valid]
  decide

theorem c1_ce_3_witness :
    (evalDirectorInsolvency2026 c1Fix11).universally_safe_all_32_corners = true ∧
    (evalDirectorInsolvency2026 c1Fix11).safe_corners_sv_count = 32 ∧
    (synthesizeSurvivalPlanC1 c1Fix02).action_mask = 3 ∧
    (synthesizeSurvivalPlanC1 c1Fix02).total_cost_cents = 800000 := by
  simp only [c1_fix_11_eval_valid, c1_fix_02_synth_valid]
  decide

theorem c1_ce_4_witness :
    (evalDirectorInsolvency2026 c1Fix13).gmbhg_30_stammkapital_breach = true ∧
    (evalDirectorInsolvency2026 c1Fix13).stammkapital_margin_cents = -1 ∧
    (evalDirectorInsolvency2026 c1Fix13).charter_clause_defeated_by_statute = true ∧
    (evalDirectorInsolvency2026 c1Fix13).deontic_upstream_forbidden_strict = true := by
  simp only [c1_fix_13_eval_valid]
  decide

theorem c1_ce_5_witness :
    (evalDirectorInsolvency2026 c1Fix21).horty_sorgfalt_cls = 0 ∧
    (evalDirectorInsolvency2026 c1Fix21).horty_sorgfalt_delta_cost = 0 ∧
    (evalDirectorInsolvency2026 c1Fix22).horty_sorgfalt_cls = 1 ∧
    (evalDirectorInsolvency2026 c1Fix22).horty_sorgfalt_delta_cost = 6 := by
  simp only [c1_fix_21_eval_valid, c1_fix_22_eval_valid]
  decide

def verifyCluster1Witnesses : Bool :=
  (evalDirectorInsolvency2026 c1Fix01 == c1ExpEval01 && synthesizeSurvivalPlanC1 c1Fix01 == c1ExpSynth01) &&
  (evalDirectorInsolvency2026 c1Fix02 == c1ExpEval02 && synthesizeSurvivalPlanC1 c1Fix02 == c1ExpSynth02) &&
  (evalDirectorInsolvency2026 c1Fix03 == c1ExpEval03 && synthesizeSurvivalPlanC1 c1Fix03 == c1ExpSynth03) &&
  (evalDirectorInsolvency2026 c1Fix04 == c1ExpEval04 && synthesizeSurvivalPlanC1 c1Fix04 == c1ExpSynth04) &&
  (evalDirectorInsolvency2026 c1Fix05 == c1ExpEval05 && synthesizeSurvivalPlanC1 c1Fix05 == c1ExpSynth05) &&
  (evalDirectorInsolvency2026 c1Fix06 == c1ExpEval06 && synthesizeSurvivalPlanC1 c1Fix06 == c1ExpSynth06) &&
  (evalDirectorInsolvency2026 c1Fix07 == c1ExpEval07 && synthesizeSurvivalPlanC1 c1Fix07 == c1ExpSynth07) &&
  (evalDirectorInsolvency2026 c1Fix08 == c1ExpEval08 && synthesizeSurvivalPlanC1 c1Fix08 == c1ExpSynth08) &&
  (evalDirectorInsolvency2026 c1Fix09 == c1ExpEval09 && synthesizeSurvivalPlanC1 c1Fix09 == c1ExpSynth09) &&
  (evalDirectorInsolvency2026 c1Fix10 == c1ExpEval10 && synthesizeSurvivalPlanC1 c1Fix10 == c1ExpSynth10) &&
  (evalDirectorInsolvency2026 c1Fix11 == c1ExpEval11 && synthesizeSurvivalPlanC1 c1Fix11 == c1ExpSynth11) &&
  (evalDirectorInsolvency2026 c1Fix12 == c1ExpEval12 && synthesizeSurvivalPlanC1 c1Fix12 == c1ExpSynth12) &&
  (evalDirectorInsolvency2026 c1Fix13 == c1ExpEval13 && synthesizeSurvivalPlanC1 c1Fix13 == c1ExpSynth13) &&
  (evalDirectorInsolvency2026 c1Fix14 == c1ExpEval14 && synthesizeSurvivalPlanC1 c1Fix14 == c1ExpSynth14) &&
  (evalDirectorInsolvency2026 c1Fix15 == c1ExpEval15 && synthesizeSurvivalPlanC1 c1Fix15 == c1ExpSynth15) &&
  (evalDirectorInsolvency2026 c1Fix16 == c1ExpEval16 && synthesizeSurvivalPlanC1 c1Fix16 == c1ExpSynth16) &&
  (evalDirectorInsolvency2026 c1Fix17 == c1ExpEval17 && synthesizeSurvivalPlanC1 c1Fix17 == c1ExpSynth17) &&
  (evalDirectorInsolvency2026 c1Fix18 == c1ExpEval18 && synthesizeSurvivalPlanC1 c1Fix18 == c1ExpSynth18) &&
  (evalDirectorInsolvency2026 c1Fix19 == c1ExpEval19 && synthesizeSurvivalPlanC1 c1Fix19 == c1ExpSynth19) &&
  (evalDirectorInsolvency2026 c1Fix20 == c1ExpEval20 && synthesizeSurvivalPlanC1 c1Fix20 == c1ExpSynth20) &&
  (evalDirectorInsolvency2026 c1Fix21 == c1ExpEval21 && synthesizeSurvivalPlanC1 c1Fix21 == c1ExpSynth21) &&
  (evalDirectorInsolvency2026 c1Fix22 == c1ExpEval22 && synthesizeSurvivalPlanC1 c1Fix22 == c1ExpSynth22) &&
  (evalDirectorInsolvency2026 c1Fix23 == c1ExpEval23 && synthesizeSurvivalPlanC1 c1Fix23 == c1ExpSynth23) &&
  (evalDirectorInsolvency2026 c1Fix24 == c1ExpEval24 && synthesizeSurvivalPlanC1 c1Fix24 == c1ExpSynth24)

theorem verifyCluster1Witnesses_valid : verifyCluster1Witnesses = true := by
  unfold verifyCluster1Witnesses
  simp only [c1_fix_01_eval_valid, c1_fix_01_synth_valid, c1_fix_02_eval_valid, c1_fix_02_synth_valid, c1_fix_03_eval_valid, c1_fix_03_synth_valid, c1_fix_04_eval_valid, c1_fix_04_synth_valid, c1_fix_05_eval_valid, c1_fix_05_synth_valid, c1_fix_06_eval_valid, c1_fix_06_synth_valid, c1_fix_07_eval_valid, c1_fix_07_synth_valid, c1_fix_08_eval_valid, c1_fix_08_synth_valid, c1_fix_09_eval_valid, c1_fix_09_synth_valid, c1_fix_10_eval_valid, c1_fix_10_synth_valid, c1_fix_11_eval_valid, c1_fix_11_synth_valid, c1_fix_12_eval_valid, c1_fix_12_synth_valid, c1_fix_13_eval_valid, c1_fix_13_synth_valid, c1_fix_14_eval_valid, c1_fix_14_synth_valid, c1_fix_15_eval_valid, c1_fix_15_synth_valid, c1_fix_16_eval_valid, c1_fix_16_synth_valid, c1_fix_17_eval_valid, c1_fix_17_synth_valid, c1_fix_18_eval_valid, c1_fix_18_synth_valid, c1_fix_19_eval_valid, c1_fix_19_synth_valid, c1_fix_20_eval_valid, c1_fix_20_synth_valid, c1_fix_21_eval_valid, c1_fix_21_synth_valid, c1_fix_22_eval_valid, c1_fix_22_synth_valid, c1_fix_23_eval_valid, c1_fix_23_synth_valid, c1_fix_24_eval_valid, c1_fix_24_synth_valid]
  decide

end NormVM.Cluster1Witnesses
