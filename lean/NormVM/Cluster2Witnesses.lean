-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.CorporateDeal2026

namespace NormVM.Cluster2Witnesses

open NormVM.CorporateDeal2026

set_option maxRecDepth 4096

def c2FixtureCount : Nat := 24

-- C2-01: Valid-Yet-Forbidden Trap: GF_Sole exceeds threshold without internal approval (GmbHG § 37(2) vs §§ 37(1), 43)
def c2Fix01 : CorporateDealInput :=
  { transaction_value_cents := 50000000
    approval_threshold_cents := 10000000
    has_internal_approval := false
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval01 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := true
    valid_yet_forbidden_trap := true
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := true
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth01 : ClauseRewriteOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 250000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_01_eval_valid : evalCorporateDeal2026 c2Fix01 = c2ExpEval01 := by
  decide

theorem c2_fix_01_synth_valid : synthesizeClauseRewriteC2 c2Fix01 = c2ExpSynth01 := by
  decide

-- C2-02: Healthy Baseline: GF_Sole notarized share transfer with internal approval (32/32 safe, €0 rewrite)
def c2Fix02 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval02 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 32
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := true
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth02 : ClauseRewriteOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_02_eval_valid : evalCorporateDeal2026 c2Fix02 = c2ExpEval02 := by
  decide

theorem c2_fix_02_synth_valid : synthesizeClauseRewriteC2 c2Fix02 = c2ExpSynth02 := by
  decide

-- C2-03: HGB § 49(2) Real-Estate Prokura Blocked: Prokura_Sole on real estate deal (UNSAT, charter cannot grant)
def c2Fix03 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := true
    rep_kind := 2
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := true
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval03 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := true
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := false
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 0
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := false
    deontic_external_power_possible := false
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 1
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth03 : ClauseRewriteOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    invalid_or_liable_corners_after := 32
    universally_safe_after := false }

theorem c2_fix_03_eval_valid : evalCorporateDeal2026 c2Fix03 = c2ExpEval03 := by
  decide

theorem c2_fix_03_synth_valid : synthesizeClauseRewriteC2 c2Fix03 = c2ExpSynth03 := by
  decide

-- C2-04: BGB § 181 Unexempted Self-Dealing Blocked -> Cured by bit3 (€6,000 exemption)
def c2Fix04 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := true
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval04 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := true
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := false
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 0
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := false
    deontic_external_power_possible := false
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 1
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth04 : ClauseRewriteOutput :=
  { found := true
    action_mask := 8
    total_cost_cents := 600000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_04_eval_valid : evalCorporateDeal2026 c2Fix04 = c2ExpEval04 := by
  decide

theorem c2_fix_04_synth_valid : synthesizeClauseRewriteC2 c2Fix04 = c2ExpSynth04 := by
  decide

-- C2-05: BGB § 181 Exempted Self-Dealing Valid (32/32 safe)
def c2Fix05 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := true
    self_dealing_181_exempted := true
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval05 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 32
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := true
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth05 : ClauseRewriteOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_05_eval_valid : evalCorporateDeal2026 c2Fix05 = c2ExpEval05 := by
  decide

theorem c2_fix_05_synth_valid : synthesizeClauseRewriteC2 c2Fix05 = c2ExpSynth05 := by
  decide

-- C2-06: BGH Evidenzprinzip (Layer B): KnownTrue counterparty bad faith defeats GmbHG § 37(2) external power
def c2Fix06 : CorporateDealInput :=
  { transaction_value_cents := 50000000
    approval_threshold_cents := 10000000
    has_internal_approval := false
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 3
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval06 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := true
    external_power_valid := false
    internal_duty_forbidden := true
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 0
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := false
    deontic_external_power_possible := false
    deontic_internal_forbidden_strict := true
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 1
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth06 : ClauseRewriteOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 250000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_06_eval_valid : evalCorporateDeal2026 c2Fix06 = c2ExpEval06 := by
  decide

theorem c2_fix_06_synth_valid : synthesizeClauseRewriteC2 c2Fix06 = c2ExpSynth06 := by
  decide

-- C2-07: Counterparty Bad Faith MissingFact (1) in Advisory Mode (0): power contested (16/32), missing_evidence_mask=1
def c2Fix07 : CorporateDealInput :=
  { transaction_value_cents := 50000000
    approval_threshold_cents := 10000000
    has_internal_approval := false
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 1
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 0
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval07 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := true
    valid_yet_forbidden_trap := true
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 16
    deal_valid_corners_count := 16
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := false
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := true
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 1
    missing_evidence_count := 1 }

def c2ExpSynth07 : ClauseRewriteOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 250000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_07_eval_valid : evalCorporateDeal2026 c2Fix07 = c2ExpEval07 := by
  decide

theorem c2_fix_07_synth_valid : synthesizeClauseRewriteC2 c2Fix07 = c2ExpSynth07 := by
  decide

-- C2-08: Same Counterparty Bad Faith MissingFact (1) in NonLiquetZPO Mode (1): unproven Claimant Evidenz fails non liquet (32/32 power valid)
def c2Fix08 : CorporateDealInput :=
  { transaction_value_cents := 50000000
    approval_threshold_cents := 10000000
    has_internal_approval := false
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 1
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval08 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := true
    valid_yet_forbidden_trap := true
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := true
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 1
    missing_evidence_count := 1 }

def c2ExpSynth08 : ClauseRewriteOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 250000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_08_eval_valid : evalCorporateDeal2026 c2Fix08 = c2ExpEval08 := by
  decide

theorem c2_fix_08_synth_valid : synthesizeClauseRewriteC2 c2Fix08 = c2ExpSynth08 := by
  decide

-- C2-09: GmbHG § 15(3) Missing Notarial Deed + LayerCContract Charter Waiver Defeated by Mandatory Statute (2500 > 500)
def c2Fix09 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := false
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := true
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval09 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := true
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := true
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := true
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 1
    horty_form_umwg_delta_cost := 2
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth09 : ClauseRewriteOutput :=
  { found := true
    action_mask := 1
    total_cost_cents := 400000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_09_eval_valid : evalCorporateDeal2026 c2Fix09 = c2ExpEval09 := by
  decide

theorem c2_fix_09_synth_valid : synthesizeClauseRewriteC2 c2Fix09 = c2ExpSynth09 := by
  decide

-- C2-10: GmbHG § 15(4) + BGB § 139 Informal Earn-Out Side-Letter (Notarized Main Deed, 16/32 contested c_1, cured by bit2 €1,500)
def c2Fix10 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := true
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval10 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := true
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 16
    power_valid_corners_count := 32
    deal_valid_corners_count := 16
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := true
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 1
    horty_form_umwg_delta_cost := 2
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth10 : ClauseRewriteOutput :=
  { found := true
    action_mask := 4
    total_cost_cents := 150000
    safe_corners_before := 16
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_10_eval_valid : evalCorporateDeal2026 c2Fix10 = c2ExpEval10 := by
  decide

theorem c2_fix_10_synth_valid : synthesizeClauseRewriteC2 c2Fix10 = c2ExpSynth10 := by
  decide

-- C2-11: Combined GmbHG § 15(3) + § 15(4) Double Form Failure -> Minimum Rewrite bit0|bit2 (mask=5, €5,500)
def c2Fix11 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := false
    informal_earnout_side_letter := true
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval11 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := true
    side_letter_defect_15_4_139 := true
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := true
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 1
    horty_form_umwg_delta_cost := 4
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth11 : ClauseRewriteOutput :=
  { found := true
    action_mask := 5
    total_cost_cents := 550000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_11_eval_valid : evalCorporateDeal2026 c2Fix11 = c2ExpEval11 := by
  decide

theorem c2_fix_11_synth_valid : synthesizeClauseRewriteC2 c2Fix11 = c2ExpSynth11 := by
  decide

-- C2-12: GmbHG § 47(4) Stimmverbot Excluding Conflicted Shares from BOTH Numerator & Denominator: (7500-2000)/(10000-2000)=6875 bps < 7500 (Fails)
def c2Fix12 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 1
    vote_yes_bps := 7500
    conflicted_shares_bps := 2000
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval12 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 6875
    effective_vote_denominator_bps := 8000
    umwg_supermajority_failed := true
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260615
    umwg_14_shifted_deadline_ymd := 20260615
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 14
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := true
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 1
    horty_form_umwg_delta_cost := 2
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth12 : ClauseRewriteOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 250000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_12_eval_valid : evalCorporateDeal2026 c2Fix12 = c2ExpEval12 := by
  decide

theorem c2_fix_12_synth_valid : synthesizeClauseRewriteC2 c2Fix12 = c2ExpSynth12 := by
  decide

-- C2-13: GmbHG § 47(4) Stimmverbot Exact 7500 bps Threshold Pass: (8000-2000)/(10000-2000)=7500 bps >= 7500 (32/32 safe)
def c2Fix13 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 1
    vote_yes_bps := 8000
    conflicted_shares_bps := 2000
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval13 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 7500
    effective_vote_denominator_bps := 8000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260615
    umwg_14_shifted_deadline_ymd := 20260615
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 14
    umwg_14_time_barred := false
    safe_corners_count := 32
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := true
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth13 : ClauseRewriteOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_13_eval_valid : evalCorporateDeal2026 c2Fix13 = c2ExpEval13 := by
  decide

theorem c2_fix_13_synth_valid : synthesizeClauseRewriteC2 c2Fix13 = c2ExpSynth13 := by
  decide

-- C2-14: UmwG § 50(2) Sonderrechte Impaired Without Affected Shareholder Consent -> Cured by bit1 (€2,500)
def c2Fix14 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 1
    vote_yes_bps := 9000
    conflicted_shares_bps := 0
    sonderrechte_impaired := true
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval14 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 9000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := true
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260615
    umwg_14_shifted_deadline_ymd := 20260615
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 14
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := true
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 1
    horty_form_umwg_delta_cost := 2
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth14 : ClauseRewriteOutput :=
  { found := true
    action_mask := 2
    total_cost_cents := 250000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_14_eval_valid : evalCorporateDeal2026 c2Fix14 = c2ExpEval14 := by
  decide

theorem c2_fix_14_synth_valid : synthesizeClauseRewriteC2 c2Fix14 = c2ExpSynth14 := by
  decide

-- C2-15: UmwG § 125 Rechtsgrundverweisung + § 134 Anlagegesellschaft Asset Split (5y solidarity, Rechtsfolgenverweisung § 134(3), cured by bit4 €9,000)
def c2Fix15 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 2
    vote_yes_bps := 8500
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := true
    operates_business_only_transferor := true
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 100000000
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval15 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 8500
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := true
    is_rechtsfolgenverweisung_134_3 := true
    anlagegesellschaft_134_triggered := true
    umwg_liability_years := 5
    spaltung_liability_exposure_cents := 100000000
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260615
    umwg_14_shifted_deadline_ymd := 20260615
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 14
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := true
    horty_power_cls := 0
    horty_form_umwg_cls := 1
    horty_form_umwg_delta_cost := 2
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth15 : ClauseRewriteOutput :=
  { found := true
    action_mask := 16
    total_cost_cents := 900000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_15_eval_valid : evalCorporateDeal2026 c2Fix15 = c2ExpEval15 := by
  decide

theorem c2_fix_15_synth_valid : synthesizeClauseRewriteC2 c2Fix15 = c2ExpSynth15 := by
  decide

-- C2-16: UmwG § 133(3) S. 3 Carve-Out Ausgliederung with 10-Year Betriebsrenten Pension Solidarity Tail -> Cured by bit3 (€6,000)
def c2Fix16 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 3
    vote_yes_bps := 8000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := true
    spaltung_operating_unit_cents := 50000000
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval16 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 8000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := true
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 10
    spaltung_liability_exposure_cents := 50000000
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260615
    umwg_14_shifted_deadline_ymd := 20260615
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 14
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := true
    horty_power_cls := 0
    horty_form_umwg_cls := 3
    horty_form_umwg_delta_cost := 1
    horty_verjaehrung_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth16 : ClauseRewriteOutput :=
  { found := true
    action_mask := 8
    total_cost_cents := 600000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_16_eval_valid : evalCorporateDeal2026 c2Fix16 = c2ExpEval16 := by
  decide

theorem c2_fix_16_synth_valid : synthesizeClauseRewriteC2 c2Fix16 = c2ExpSynth16 := by
  decide

-- C2-17: Multi-Defect Spaltung Deal (§ 15(3)/UmwG § 6 + § 181 + § 134 Anlagegesellschaft) -> Exact Multi-Bit Rewrite mask=25 (€19,000)
def c2Fix17 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := true
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := false
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 2
    vote_yes_bps := 8000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := true
    operates_business_only_transferor := true
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 80000000
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval17 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := true
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := false
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 8000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := true
    is_rechtsgrundverweisung_125 := true
    is_rechtsfolgenverweisung_134_3 := true
    anlagegesellschaft_134_triggered := true
    umwg_liability_years := 5
    spaltung_liability_exposure_cents := 80000000
    deal_valid_strict := false
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260615
    umwg_14_shifted_deadline_ymd := 20260615
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 14
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 0
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 32
    universally_safe_all_32_corners := false
    deontic_external_power_strict := false
    deontic_external_power_possible := false
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := true
    deontic_spaltung_liability_strict := true
    horty_power_cls := 1
    horty_form_umwg_cls := 1
    horty_form_umwg_delta_cost := 4
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth17 : ClauseRewriteOutput :=
  { found := true
    action_mask := 25
    total_cost_cents := 1900000
    safe_corners_before := 0
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_17_eval_valid : evalCorporateDeal2026 c2Fix17 = c2ExpEval17 := by
  decide

theorem c2_fix_17_synth_valid : synthesizeClauseRewriteC2 c2Fix17 = c2ExpSynth17 := by
  decide

-- C2-18: BGB § 199(1) Dec-31 Ultimo + § 203 S. 2 3-Month Ablaufhemmung Exact Last Timely Day (2027-01-15, margin=0, 32/32 safe)
def c2Fix18 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2022
    claim_arose_month := 5
    claim_arose_day := 10
    knowledge_year := 2023
    knowledge_month := 2
    knowledge_day := 15
    tolling_start_days := 1000
    tolling_days_negotiation_203 := 10
    neg_end_year := 2026
    neg_end_month := 10
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2027
    action_month := 1
    action_day := 15
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval18 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20261231
    prescription_expiry_ymd := 20270115
    prescription_margin_days := 0
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := true
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 32
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := true
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth18 : ClauseRewriteOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_18_eval_valid : evalCorporateDeal2026 c2Fix18 = c2ExpEval18 := by
  decide

theorem c2_fix_18_synth_valid : synthesizeClauseRewriteC2 c2Fix18 = c2ExpSynth18 := by
  decide

-- C2-19: BGB § 203 S. 2 Ablaufhemmung 1-Day Cliff (action 2027-01-16, margin=-1, time-barred, UNSAT)
def c2Fix19 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2022
    claim_arose_month := 5
    claim_arose_day := 10
    knowledge_year := 2023
    knowledge_month := 2
    knowledge_day := 15
    tolling_start_days := 1000
    tolling_days_negotiation_203 := 10
    neg_end_year := 2026
    neg_end_month := 10
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2027
    action_month := 1
    action_day := 16
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval19 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20261231
    prescription_expiry_ymd := 20270115
    prescription_margin_days := -1
    prescription_time_barred := true
    ablaufhemmung_203_s2_active := true
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth19 : ClauseRewriteOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    invalid_or_liable_corners_after := 32
    universally_safe_after := false }

theorem c2_fix_19_eval_valid : evalCorporateDeal2026 c2Fix19 = c2ExpEval19 := by
  decide

theorem c2_fix_19_synth_valid : synthesizeClauseRewriteC2 c2Fix19 = c2ExpSynth19 := by
  decide

-- C2-20: BGB § 212 Neubeginn Restart + § 204 Litigation Tolling (90d from 2026-06-15 -> 2026-09-13, timely on 2026-09-01)
def c2Fix20 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2020
    claim_arose_month := 3
    claim_arose_day := 1
    knowledge_year := 2020
    knowledge_month := 4
    knowledge_day := 1
    tolling_start_days := 100
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 90
    restarted_neubeginn_212 := true
    restarted_year := 2023
    restarted_month := 6
    restarted_day := 15
    action_year := 2026
    action_month := 9
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval20 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20260615
    prescription_expiry_ymd := 20260913
    prescription_margin_days := 12
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 32
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := true
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth20 : ClauseRewriteOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_20_eval_valid : evalCorporateDeal2026 c2Fix20 = c2ExpEval20 := by
  decide

theorem c2_fix_20_synth_valid : synthesizeClauseRewriteC2 c2Fix20 = c2ExpSynth20 := by
  decide

-- C2-21: UmwG § 14(1) 1-Month Deadline in Bavaria DE-BY: Fronleichnam 2026-06-04 shifts via BGB § 193 to 2026-06-05 (margin=0, timely)
def c2Fix21 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 1
    vote_yes_bps := 8000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 4
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 4
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 5
    holiday_mask := 1
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval21 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 8000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1305
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260604
    umwg_14_shifted_deadline_ymd := 20260605
    umwg_14_bgb193_shift_days := 1
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 16
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth21 : ClauseRewriteOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 16
    safe_corners_after := 16
    invalid_or_liable_corners_after := 16
    universally_safe_after := false }

theorem c2_fix_21_eval_valid : evalCorporateDeal2026 c2Fix21 = c2ExpEval21 := by
  decide

theorem c2_fix_21_synth_valid : synthesizeClauseRewriteC2 c2Fix21 = c2ExpSynth21 := by
  decide

-- C2-22: Same UmwG § 14(1) 1-Month Deadline in Berlin DE-BE: No Fronleichnam (holiday_mask=0 -> 2026-06-04, action 2026-06-05 time-barred, UNSAT)
def c2Fix22 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := false
    kommanditist_voted_approval := false
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := false
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 1
    vote_yes_bps := 8000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 4
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 4
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 5
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval22 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 8000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1305
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 20260604
    umwg_14_shifted_deadline_ymd := 20260604
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := -1
    umwg_14_time_barred := true
    safe_corners_count := 0
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 1
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth22 : ClauseRewriteOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    invalid_or_liable_corners_after := 32
    universally_safe_after := false }

theorem c2_fix_22_eval_valid : evalCorporateDeal2026 c2Fix22 = c2ExpEval22 := by
  decide

theorem c2_fix_22_synth_valid : synthesizeClauseRewriteC2 c2Fix22 = c2ExpSynth22 := by
  decide

-- C2-23: Pre-MoPeG Bitemporal Regime (as_of_ymd=20231215): Einheits-KG Kommanditist organic vote barred by HGB § 170 a.F. (UNSAT)
def c2Fix23 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := true
    kommanditist_voted_approval := true
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20231215
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval23 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := true
    evidenz_abuse_strict := false
    external_power_valid := false
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := false
    pre_mopeg_regime := true
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 0
    power_valid_corners_count := 0
    deal_valid_corners_count := 0
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := false
    deontic_external_power_strict := false
    deontic_external_power_possible := false
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 1
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth23 : ClauseRewriteOutput :=
  { found := false
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 0
    safe_corners_after := 0
    invalid_or_liable_corners_after := 32
    universally_safe_after := false }

theorem c2_fix_23_eval_valid : evalCorporateDeal2026 c2Fix23 = c2ExpEval23 := by
  decide

theorem c2_fix_23_synth_valid : synthesizeClauseRewriteC2 c2Fix23 = c2ExpSynth23 := by
  decide

-- C2-24: Post-MoPeG Bitemporal Regime (as_of_ymd=20261209): Identical Einheits-KG Kommanditist vote valid under HGB § 170(2) n.F. (32/32 safe)
def c2Fix24 : CorporateDealInput :=
  { transaction_value_cents := 5000000
    approval_threshold_cents := 10000000
    has_internal_approval := true
    is_real_estate_deal := false
    rep_kind := 0
    joint_co_signer_present := false
    self_dealing_181_present := false
    self_dealing_181_exempted := false
    einheits_kg_mode := true
    kommanditist_voted_approval := true
    counterparty_bad_faith_epistemic := 0
    share_transfer_deal := true
    notarial_deed_present := true
    informal_earnout_side_letter := false
    charter_waives_notarial_or_mandatory := false
    umwg_kind := 0
    vote_yes_bps := 10000
    conflicted_shares_bps := 0
    sonderrechte_impaired := false
    sonderrechte_consented := false
    anlagegesellschaft_asset_split := false
    operates_business_only_transferor := false
    pension_obligation_claim := false
    spaltung_operating_unit_cents := 0
    claim_arose_year := 2026
    claim_arose_month := 5
    claim_arose_day := 15
    knowledge_year := 2026
    knowledge_month := 5
    knowledge_day := 15
    tolling_start_days := 0
    tolling_days_negotiation_203 := 0
    neg_end_year := 2026
    neg_end_month := 5
    neg_end_day := 15
    litigation_tolling_days_204 := 0
    restarted_neubeginn_212 := false
    restarted_year := 2026
    restarted_month := 5
    restarted_day := 15
    action_year := 2026
    action_month := 6
    action_day := 1
    holiday_mask := 0
    as_of_ymd := 20261209
    epistemic_mode := 1
    enable_layer_b := true
    enable_layer_c := true }

def c2ExpEval24 : CorporateDealOutput :=
  { has_base_authority := true
    prokura_49_2_real_estate_blocked := false
    bgb_181_blocked := false
    einheits_kg_170_blocked := false
    evidenz_abuse_strict := false
    external_power_valid := true
    internal_duty_forbidden := false
    valid_yet_forbidden_trap := false
    form_defect_15_3 := false
    side_letter_defect_15_4_139 := false
    effective_vote_bps := 10000
    effective_vote_denominator_bps := 10000
    umwg_supermajority_failed := false
    umwg_sonderrechte_failed := false
    umwg_notarial_failed := false
    is_rechtsgrundverweisung_125 := false
    is_rechtsfolgenverweisung_134_3 := false
    anlagegesellschaft_134_triggered := false
    umwg_liability_years := 0
    spaltung_liability_exposure_cents := 0
    deal_valid_strict := true
    pre_mopeg_regime := false
    charter_clause_defeated_by_statute := false
    prescription_base_expiry_ymd := 20291231
    prescription_expiry_ymd := 20291231
    prescription_margin_days := 1309
    prescription_time_barred := false
    ablaufhemmung_203_s2_active := false
    umwg_14_raw_deadline_ymd := 0
    umwg_14_shifted_deadline_ymd := 0
    umwg_14_bgb193_shift_days := 0
    umwg_14_margin_days := 0
    umwg_14_time_barred := false
    safe_corners_count := 32
    power_valid_corners_count := 32
    deal_valid_corners_count := 32
    spaltung_liable_corners_count := 0
    universally_safe_all_32_corners := true
    deontic_external_power_strict := true
    deontic_external_power_possible := true
    deontic_internal_forbidden_strict := false
    deontic_deal_invalid_strict := false
    deontic_spaltung_liability_strict := false
    horty_power_cls := 0
    horty_form_umwg_cls := 0
    horty_form_umwg_delta_cost := 0
    horty_verjaehrung_cls := 0
    missing_evidence_mask := 0
    missing_evidence_count := 0 }

def c2ExpSynth24 : ClauseRewriteOutput :=
  { found := true
    action_mask := 0
    total_cost_cents := 0
    safe_corners_before := 32
    safe_corners_after := 32
    invalid_or_liable_corners_after := 0
    universally_safe_after := true }

theorem c2_fix_24_eval_valid : evalCorporateDeal2026 c2Fix24 = c2ExpEval24 := by
  decide

theorem c2_fix_24_synth_valid : synthesizeClauseRewriteC2 c2Fix24 = c2ExpSynth24 := by
  decide

-- C2-CE-1..C2-CE-6 Counterexample & Witness Theorems
theorem c2_ce_1_witness :
    (evalCorporateDeal2026 c2Fix01).external_power_valid = true ∧
    (evalCorporateDeal2026 c2Fix01).internal_duty_forbidden = true ∧
    (evalCorporateDeal2026 c2Fix01).valid_yet_forbidden_trap = true ∧
    (evalCorporateDeal2026 c2Fix01).deal_valid_strict = true ∧
    (evalCorporateDeal2026 c2Fix01).deontic_external_power_strict = true ∧
    (evalCorporateDeal2026 c2Fix01).deontic_internal_forbidden_strict = true ∧
    (evalCorporateDeal2026 c2Fix06).evidenz_abuse_strict = true ∧
    (evalCorporateDeal2026 c2Fix06).external_power_valid = false ∧
    (evalCorporateDeal2026 c2Fix06).valid_yet_forbidden_trap = false := by
  simp only [c2_fix_01_eval_valid, c2_fix_06_eval_valid]
  decide

theorem c2_ce_2_witness :
    (evalCorporateDeal2026 c2Fix03).has_base_authority = true ∧
    (evalCorporateDeal2026 c2Fix03).prokura_49_2_real_estate_blocked = true ∧
    (evalCorporateDeal2026 c2Fix03).external_power_valid = false ∧
    (synthesizeClauseRewriteC2 c2Fix03).found = false ∧
    (evalCorporateDeal2026 c2Fix04).bgb_181_blocked = true ∧
    (evalCorporateDeal2026 c2Fix04).external_power_valid = false ∧
    (synthesizeClauseRewriteC2 c2Fix04).found = true ∧
    (synthesizeClauseRewriteC2 c2Fix04).action_mask = 8 ∧
    (evalCorporateDeal2026 c2Fix05).bgb_181_blocked = false ∧
    (evalCorporateDeal2026 c2Fix05).external_power_valid = true ∧
    (evalCorporateDeal2026 c2Fix05).universally_safe_all_32_corners = true := by
  simp only [c2_fix_03_eval_valid, c2_fix_03_synth_valid, c2_fix_04_eval_valid, c2_fix_04_synth_valid, c2_fix_05_eval_valid]
  decide

theorem c2_ce_3_witness :
    (evalCorporateDeal2026 c2Fix09).form_defect_15_3 = true ∧
    (evalCorporateDeal2026 c2Fix09).charter_clause_defeated_by_statute = true ∧
    (evalCorporateDeal2026 c2Fix09).deontic_deal_invalid_strict = true ∧
    (evalCorporateDeal2026 c2Fix10).side_letter_defect_15_4_139 = true ∧
    (evalCorporateDeal2026 c2Fix10).safe_corners_count = 16 ∧
    (synthesizeClauseRewriteC2 c2Fix10).action_mask = 4 ∧
    (synthesizeClauseRewriteC2 c2Fix10).total_cost_cents = 150000 ∧
    (evalCorporateDeal2026 c2Fix12).effective_vote_bps = 6875 ∧
    (evalCorporateDeal2026 c2Fix12).umwg_supermajority_failed = true ∧
    (evalCorporateDeal2026 c2Fix13).effective_vote_bps = 7500 ∧
    (evalCorporateDeal2026 c2Fix13).umwg_supermajority_failed = false ∧
    (evalCorporateDeal2026 c2Fix13).universally_safe_all_32_corners = true := by
  simp only [c2_fix_09_eval_valid, c2_fix_10_eval_valid, c2_fix_10_synth_valid, c2_fix_12_eval_valid, c2_fix_13_eval_valid]
  decide

theorem c2_ce_4_witness :
    (evalCorporateDeal2026 c2Fix15).is_rechtsgrundverweisung_125 = true ∧
    (evalCorporateDeal2026 c2Fix15).is_rechtsfolgenverweisung_134_3 = true ∧
    (evalCorporateDeal2026 c2Fix15).anlagegesellschaft_134_triggered = true ∧
    (evalCorporateDeal2026 c2Fix15).umwg_liability_years = 5 ∧
    (evalCorporateDeal2026 c2Fix15).spaltung_liability_exposure_cents = 100000000 ∧
    (synthesizeClauseRewriteC2 c2Fix15).action_mask = 16 ∧
    (evalCorporateDeal2026 c2Fix16).is_rechtsgrundverweisung_125 = true ∧
    (evalCorporateDeal2026 c2Fix16).is_rechtsfolgenverweisung_134_3 = false ∧
    (evalCorporateDeal2026 c2Fix16).umwg_liability_years = 10 ∧
    (evalCorporateDeal2026 c2Fix16).spaltung_liability_exposure_cents = 50000000 ∧
    (synthesizeClauseRewriteC2 c2Fix17).action_mask = 25 ∧
    (synthesizeClauseRewriteC2 c2Fix17).total_cost_cents = 1900000 := by
  simp only [c2_fix_15_eval_valid, c2_fix_15_synth_valid, c2_fix_16_eval_valid, c2_fix_17_synth_valid]
  decide

theorem c2_ce_5_witness :
    (evalCorporateDeal2026 c2Fix18).ablaufhemmung_203_s2_active = true ∧
    (evalCorporateDeal2026 c2Fix18).prescription_expiry_ymd = 20270115 ∧
    (evalCorporateDeal2026 c2Fix18).prescription_margin_days = 0 ∧
    (evalCorporateDeal2026 c2Fix18).prescription_time_barred = false ∧
    (evalCorporateDeal2026 c2Fix19).prescription_margin_days = -1 ∧
    (evalCorporateDeal2026 c2Fix19).prescription_time_barred = true ∧
    (synthesizeClauseRewriteC2 c2Fix19).found = false ∧
    (evalCorporateDeal2026 c2Fix21).umwg_14_raw_deadline_ymd = 20260604 ∧
    (evalCorporateDeal2026 c2Fix21).umwg_14_shifted_deadline_ymd = 20260605 ∧
    (evalCorporateDeal2026 c2Fix21).umwg_14_bgb193_shift_days = 1 ∧
    (evalCorporateDeal2026 c2Fix21).umwg_14_time_barred = false ∧
    (evalCorporateDeal2026 c2Fix22).umwg_14_bgb193_shift_days = 0 ∧
    (evalCorporateDeal2026 c2Fix22).umwg_14_margin_days = -1 ∧
    (evalCorporateDeal2026 c2Fix22).umwg_14_time_barred = true := by
  simp only [c2_fix_18_eval_valid, c2_fix_19_eval_valid, c2_fix_19_synth_valid, c2_fix_21_eval_valid, c2_fix_22_eval_valid]
  decide

theorem c2_ce_6_witness :
    (evalCorporateDeal2026 c2Fix23).pre_mopeg_regime = true ∧
    (evalCorporateDeal2026 c2Fix23).einheits_kg_170_blocked = true ∧
    (evalCorporateDeal2026 c2Fix23).external_power_valid = false ∧
    (evalCorporateDeal2026 c2Fix24).pre_mopeg_regime = false ∧
    (evalCorporateDeal2026 c2Fix24).einheits_kg_170_blocked = false ∧
    (evalCorporateDeal2026 c2Fix24).external_power_valid = true ∧
    (evalCorporateDeal2026 c2Fix24).universally_safe_all_32_corners = true ∧
    (evalCorporateDeal2026 c2Fix07).power_valid_corners_count = 16 ∧
    (evalCorporateDeal2026 c2Fix07).deontic_external_power_strict = false ∧
    (evalCorporateDeal2026 c2Fix07).deontic_external_power_possible = true ∧
    (evalCorporateDeal2026 c2Fix07).missing_evidence_mask = 1 ∧
    (evalCorporateDeal2026 c2Fix08).power_valid_corners_count = 32 ∧
    (evalCorporateDeal2026 c2Fix08).deontic_external_power_strict = true ∧
    (evalCorporateDeal2026 c2Fix08).missing_evidence_mask = 1 := by
  simp only [c2_fix_23_eval_valid, c2_fix_24_eval_valid, c2_fix_07_eval_valid, c2_fix_08_eval_valid]
  decide

def verifyCluster2Witnesses : Bool :=
  (evalCorporateDeal2026 c2Fix01 == c2ExpEval01 && synthesizeClauseRewriteC2 c2Fix01 == c2ExpSynth01) &&
  (evalCorporateDeal2026 c2Fix02 == c2ExpEval02 && synthesizeClauseRewriteC2 c2Fix02 == c2ExpSynth02) &&
  (evalCorporateDeal2026 c2Fix03 == c2ExpEval03 && synthesizeClauseRewriteC2 c2Fix03 == c2ExpSynth03) &&
  (evalCorporateDeal2026 c2Fix04 == c2ExpEval04 && synthesizeClauseRewriteC2 c2Fix04 == c2ExpSynth04) &&
  (evalCorporateDeal2026 c2Fix05 == c2ExpEval05 && synthesizeClauseRewriteC2 c2Fix05 == c2ExpSynth05) &&
  (evalCorporateDeal2026 c2Fix06 == c2ExpEval06 && synthesizeClauseRewriteC2 c2Fix06 == c2ExpSynth06) &&
  (evalCorporateDeal2026 c2Fix07 == c2ExpEval07 && synthesizeClauseRewriteC2 c2Fix07 == c2ExpSynth07) &&
  (evalCorporateDeal2026 c2Fix08 == c2ExpEval08 && synthesizeClauseRewriteC2 c2Fix08 == c2ExpSynth08) &&
  (evalCorporateDeal2026 c2Fix09 == c2ExpEval09 && synthesizeClauseRewriteC2 c2Fix09 == c2ExpSynth09) &&
  (evalCorporateDeal2026 c2Fix10 == c2ExpEval10 && synthesizeClauseRewriteC2 c2Fix10 == c2ExpSynth10) &&
  (evalCorporateDeal2026 c2Fix11 == c2ExpEval11 && synthesizeClauseRewriteC2 c2Fix11 == c2ExpSynth11) &&
  (evalCorporateDeal2026 c2Fix12 == c2ExpEval12 && synthesizeClauseRewriteC2 c2Fix12 == c2ExpSynth12) &&
  (evalCorporateDeal2026 c2Fix13 == c2ExpEval13 && synthesizeClauseRewriteC2 c2Fix13 == c2ExpSynth13) &&
  (evalCorporateDeal2026 c2Fix14 == c2ExpEval14 && synthesizeClauseRewriteC2 c2Fix14 == c2ExpSynth14) &&
  (evalCorporateDeal2026 c2Fix15 == c2ExpEval15 && synthesizeClauseRewriteC2 c2Fix15 == c2ExpSynth15) &&
  (evalCorporateDeal2026 c2Fix16 == c2ExpEval16 && synthesizeClauseRewriteC2 c2Fix16 == c2ExpSynth16) &&
  (evalCorporateDeal2026 c2Fix17 == c2ExpEval17 && synthesizeClauseRewriteC2 c2Fix17 == c2ExpSynth17) &&
  (evalCorporateDeal2026 c2Fix18 == c2ExpEval18 && synthesizeClauseRewriteC2 c2Fix18 == c2ExpSynth18) &&
  (evalCorporateDeal2026 c2Fix19 == c2ExpEval19 && synthesizeClauseRewriteC2 c2Fix19 == c2ExpSynth19) &&
  (evalCorporateDeal2026 c2Fix20 == c2ExpEval20 && synthesizeClauseRewriteC2 c2Fix20 == c2ExpSynth20) &&
  (evalCorporateDeal2026 c2Fix21 == c2ExpEval21 && synthesizeClauseRewriteC2 c2Fix21 == c2ExpSynth21) &&
  (evalCorporateDeal2026 c2Fix22 == c2ExpEval22 && synthesizeClauseRewriteC2 c2Fix22 == c2ExpSynth22) &&
  (evalCorporateDeal2026 c2Fix23 == c2ExpEval23 && synthesizeClauseRewriteC2 c2Fix23 == c2ExpSynth23) &&
  (evalCorporateDeal2026 c2Fix24 == c2ExpEval24 && synthesizeClauseRewriteC2 c2Fix24 == c2ExpSynth24)

theorem verifyCluster2Witnesses_valid : verifyCluster2Witnesses = true := by
  unfold verifyCluster2Witnesses
  simp only [c2_fix_01_eval_valid, c2_fix_01_synth_valid, c2_fix_02_eval_valid, c2_fix_02_synth_valid, c2_fix_03_eval_valid, c2_fix_03_synth_valid, c2_fix_04_eval_valid, c2_fix_04_synth_valid, c2_fix_05_eval_valid, c2_fix_05_synth_valid, c2_fix_06_eval_valid, c2_fix_06_synth_valid, c2_fix_07_eval_valid, c2_fix_07_synth_valid, c2_fix_08_eval_valid, c2_fix_08_synth_valid, c2_fix_09_eval_valid, c2_fix_09_synth_valid, c2_fix_10_eval_valid, c2_fix_10_synth_valid, c2_fix_11_eval_valid, c2_fix_11_synth_valid, c2_fix_12_eval_valid, c2_fix_12_synth_valid, c2_fix_13_eval_valid, c2_fix_13_synth_valid, c2_fix_14_eval_valid, c2_fix_14_synth_valid, c2_fix_15_eval_valid, c2_fix_15_synth_valid, c2_fix_16_eval_valid, c2_fix_16_synth_valid, c2_fix_17_eval_valid, c2_fix_17_synth_valid, c2_fix_18_eval_valid, c2_fix_18_synth_valid, c2_fix_19_eval_valid, c2_fix_19_synth_valid, c2_fix_20_eval_valid, c2_fix_20_synth_valid, c2_fix_21_eval_valid, c2_fix_21_synth_valid, c2_fix_22_eval_valid, c2_fix_22_synth_valid, c2_fix_23_eval_valid, c2_fix_23_synth_valid, c2_fix_24_eval_valid, c2_fix_24_synth_valid]
  decide

end NormVM.Cluster2Witnesses
