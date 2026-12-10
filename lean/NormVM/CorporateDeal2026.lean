-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DeonticCore
import NormVM.HortyPrecedent
import NormVM.BgbDeadlines

namespace NormVM.CorporateDeal2026

open NormVM.BgbDeadlines
open NormVM.DeonticCore
open NormVM.HortyPrecedent

def MOPEG_EFFECTIVE_YMD : Int := 20240101
def UMWG_SUPERMAJORITY_BPS : Int := 7500
def BPS_FULL_DENOMINATOR : Int := 10000
def BGB_195_REGULAR_MONTHS : Int := 36
def BGB_199_MAX_CAP_MONTHS : Int := 120
def BGB_203_S2_ABLAUF_MONTHS : Int := 3
def UMWG_14_CHALLENGE_MONTHS : Int := 1
def UMWG_133_STANDARD_YEARS : Int := 5
def UMWG_133_PENSION_YEARS : Int := 10

def ACT_BIND_EXTERNAL : Nat := 0
def ACT_INTERNAL_DUTY : Nat := 1
def ACT_FORM_AND_UMWG : Nat := 2
def ACT_CLAIM_ENFORCE : Nat := 3
def ACT_OMIT_DEAL : Nat := 4

def CONTESTED_DIM_K : Int := 5
def TOTAL_CORNERS : Int := 32

structure CorporateDealInput where
  transaction_value_cents : Int
  approval_threshold_cents : Int
  has_internal_approval : Bool
  is_real_estate_deal : Bool
  rep_kind : Int
  joint_co_signer_present : Bool
  self_dealing_181_present : Bool
  self_dealing_181_exempted : Bool
  einheits_kg_mode : Bool
  kommanditist_voted_approval : Bool
  counterparty_bad_faith_epistemic : Int
  share_transfer_deal : Bool
  notarial_deed_present : Bool
  informal_earnout_side_letter : Bool
  charter_waives_notarial_or_mandatory : Bool
  umwg_kind : Int
  vote_yes_bps : Int
  conflicted_shares_bps : Int
  sonderrechte_impaired : Bool
  sonderrechte_consented : Bool
  anlagegesellschaft_asset_split : Bool
  operates_business_only_transferor : Bool
  pension_obligation_claim : Bool
  spaltung_operating_unit_cents : Int
  claim_arose_year : Int
  claim_arose_month : Int
  claim_arose_day : Int
  knowledge_year : Int
  knowledge_month : Int
  knowledge_day : Int
  tolling_start_days : Int
  tolling_days_negotiation_203 : Int
  neg_end_year : Int
  neg_end_month : Int
  neg_end_day : Int
  litigation_tolling_days_204 : Int
  restarted_neubeginn_212 : Bool
  restarted_year : Int
  restarted_month : Int
  restarted_day : Int
  action_year : Int
  action_month : Int
  action_day : Int
  holiday_mask : Int
  as_of_ymd : Int
  epistemic_mode : Int
  enable_layer_b : Bool
  enable_layer_c : Bool
  deriving Inhabited

def eqCorporateDealInput (a b : CorporateDealInput) : Bool :=
  a.transaction_value_cents == b.transaction_value_cents &&
  a.approval_threshold_cents == b.approval_threshold_cents &&
  a.has_internal_approval == b.has_internal_approval &&
  a.is_real_estate_deal == b.is_real_estate_deal &&
  a.rep_kind == b.rep_kind &&
  a.joint_co_signer_present == b.joint_co_signer_present &&
  a.self_dealing_181_present == b.self_dealing_181_present &&
  a.self_dealing_181_exempted == b.self_dealing_181_exempted &&
  a.einheits_kg_mode == b.einheits_kg_mode &&
  a.kommanditist_voted_approval == b.kommanditist_voted_approval &&
  a.counterparty_bad_faith_epistemic == b.counterparty_bad_faith_epistemic &&
  a.share_transfer_deal == b.share_transfer_deal &&
  a.notarial_deed_present == b.notarial_deed_present &&
  a.informal_earnout_side_letter == b.informal_earnout_side_letter &&
  a.charter_waives_notarial_or_mandatory == b.charter_waives_notarial_or_mandatory &&
  a.umwg_kind == b.umwg_kind &&
  a.vote_yes_bps == b.vote_yes_bps &&
  a.conflicted_shares_bps == b.conflicted_shares_bps &&
  a.sonderrechte_impaired == b.sonderrechte_impaired &&
  a.sonderrechte_consented == b.sonderrechte_consented &&
  a.anlagegesellschaft_asset_split == b.anlagegesellschaft_asset_split &&
  a.operates_business_only_transferor == b.operates_business_only_transferor &&
  a.pension_obligation_claim == b.pension_obligation_claim &&
  a.spaltung_operating_unit_cents == b.spaltung_operating_unit_cents &&
  a.claim_arose_year == b.claim_arose_year &&
  a.claim_arose_month == b.claim_arose_month &&
  a.claim_arose_day == b.claim_arose_day &&
  a.knowledge_year == b.knowledge_year &&
  a.knowledge_month == b.knowledge_month &&
  a.knowledge_day == b.knowledge_day &&
  a.tolling_start_days == b.tolling_start_days &&
  a.tolling_days_negotiation_203 == b.tolling_days_negotiation_203 &&
  a.neg_end_year == b.neg_end_year &&
  a.neg_end_month == b.neg_end_month &&
  a.neg_end_day == b.neg_end_day &&
  a.litigation_tolling_days_204 == b.litigation_tolling_days_204 &&
  a.restarted_neubeginn_212 == b.restarted_neubeginn_212 &&
  a.restarted_year == b.restarted_year &&
  a.restarted_month == b.restarted_month &&
  a.restarted_day == b.restarted_day &&
  a.action_year == b.action_year &&
  a.action_month == b.action_month &&
  a.action_day == b.action_day &&
  a.holiday_mask == b.holiday_mask &&
  a.as_of_ymd == b.as_of_ymd &&
  a.epistemic_mode == b.epistemic_mode &&
  a.enable_layer_b == b.enable_layer_b &&
  a.enable_layer_c == b.enable_layer_c

theorem eqCorporateDealInput_iff (a b : CorporateDealInput) :
    eqCorporateDealInput a b = true ↔ a = b := by
  cases a; cases b
  simp only [eqCorporateDealInput, Bool.and_eq_true, beq_iff_eq, CorporateDealInput.mk.injEq, and_assoc]

instance : DecidableEq CorporateDealInput := fun a b =>
  if h : eqCorporateDealInput a b = true then isTrue ((eqCorporateDealInput_iff a b).mp h)
  else isFalse (fun heq => h ((eqCorporateDealInput_iff a b).mpr heq))

instance : BEq CorporateDealInput := ⟨eqCorporateDealInput⟩

structure CorporateDealOutput where
  has_base_authority : Bool
  prokura_49_2_real_estate_blocked : Bool
  bgb_181_blocked : Bool
  einheits_kg_170_blocked : Bool
  evidenz_abuse_strict : Bool
  external_power_valid : Bool
  internal_duty_forbidden : Bool
  valid_yet_forbidden_trap : Bool
  form_defect_15_3 : Bool
  side_letter_defect_15_4_139 : Bool
  effective_vote_bps : Int
  effective_vote_denominator_bps : Int
  umwg_supermajority_failed : Bool
  umwg_sonderrechte_failed : Bool
  umwg_notarial_failed : Bool
  is_rechtsgrundverweisung_125 : Bool
  is_rechtsfolgenverweisung_134_3 : Bool
  anlagegesellschaft_134_triggered : Bool
  umwg_liability_years : Int
  spaltung_liability_exposure_cents : Int
  deal_valid_strict : Bool
  pre_mopeg_regime : Bool
  charter_clause_defeated_by_statute : Bool
  prescription_base_expiry_ymd : Int
  prescription_expiry_ymd : Int
  prescription_margin_days : Int
  prescription_time_barred : Bool
  ablaufhemmung_203_s2_active : Bool
  umwg_14_raw_deadline_ymd : Int
  umwg_14_shifted_deadline_ymd : Int
  umwg_14_bgb193_shift_days : Int
  umwg_14_margin_days : Int
  umwg_14_time_barred : Bool
  safe_corners_count : Int
  power_valid_corners_count : Int
  deal_valid_corners_count : Int
  spaltung_liable_corners_count : Int
  universally_safe_all_32_corners : Bool
  deontic_external_power_strict : Bool
  deontic_external_power_possible : Bool
  deontic_internal_forbidden_strict : Bool
  deontic_deal_invalid_strict : Bool
  deontic_spaltung_liability_strict : Bool
  horty_power_cls : Int
  horty_form_umwg_cls : Int
  horty_form_umwg_delta_cost : Int
  horty_verjaehrung_cls : Int
  missing_evidence_mask : Int
  missing_evidence_count : Int
  deriving Inhabited

def eqCorporateDealOutput (a b : CorporateDealOutput) : Bool :=
  a.has_base_authority == b.has_base_authority &&
  a.prokura_49_2_real_estate_blocked == b.prokura_49_2_real_estate_blocked &&
  a.bgb_181_blocked == b.bgb_181_blocked &&
  a.einheits_kg_170_blocked == b.einheits_kg_170_blocked &&
  a.evidenz_abuse_strict == b.evidenz_abuse_strict &&
  a.external_power_valid == b.external_power_valid &&
  a.internal_duty_forbidden == b.internal_duty_forbidden &&
  a.valid_yet_forbidden_trap == b.valid_yet_forbidden_trap &&
  a.form_defect_15_3 == b.form_defect_15_3 &&
  a.side_letter_defect_15_4_139 == b.side_letter_defect_15_4_139 &&
  a.effective_vote_bps == b.effective_vote_bps &&
  a.effective_vote_denominator_bps == b.effective_vote_denominator_bps &&
  a.umwg_supermajority_failed == b.umwg_supermajority_failed &&
  a.umwg_sonderrechte_failed == b.umwg_sonderrechte_failed &&
  a.umwg_notarial_failed == b.umwg_notarial_failed &&
  a.is_rechtsgrundverweisung_125 == b.is_rechtsgrundverweisung_125 &&
  a.is_rechtsfolgenverweisung_134_3 == b.is_rechtsfolgenverweisung_134_3 &&
  a.anlagegesellschaft_134_triggered == b.anlagegesellschaft_134_triggered &&
  a.umwg_liability_years == b.umwg_liability_years &&
  a.spaltung_liability_exposure_cents == b.spaltung_liability_exposure_cents &&
  a.deal_valid_strict == b.deal_valid_strict &&
  a.pre_mopeg_regime == b.pre_mopeg_regime &&
  a.charter_clause_defeated_by_statute == b.charter_clause_defeated_by_statute &&
  a.prescription_base_expiry_ymd == b.prescription_base_expiry_ymd &&
  a.prescription_expiry_ymd == b.prescription_expiry_ymd &&
  a.prescription_margin_days == b.prescription_margin_days &&
  a.prescription_time_barred == b.prescription_time_barred &&
  a.ablaufhemmung_203_s2_active == b.ablaufhemmung_203_s2_active &&
  a.umwg_14_raw_deadline_ymd == b.umwg_14_raw_deadline_ymd &&
  a.umwg_14_shifted_deadline_ymd == b.umwg_14_shifted_deadline_ymd &&
  a.umwg_14_bgb193_shift_days == b.umwg_14_bgb193_shift_days &&
  a.umwg_14_margin_days == b.umwg_14_margin_days &&
  a.umwg_14_time_barred == b.umwg_14_time_barred &&
  a.safe_corners_count == b.safe_corners_count &&
  a.power_valid_corners_count == b.power_valid_corners_count &&
  a.deal_valid_corners_count == b.deal_valid_corners_count &&
  a.spaltung_liable_corners_count == b.spaltung_liable_corners_count &&
  a.universally_safe_all_32_corners == b.universally_safe_all_32_corners &&
  a.deontic_external_power_strict == b.deontic_external_power_strict &&
  a.deontic_external_power_possible == b.deontic_external_power_possible &&
  a.deontic_internal_forbidden_strict == b.deontic_internal_forbidden_strict &&
  a.deontic_deal_invalid_strict == b.deontic_deal_invalid_strict &&
  a.deontic_spaltung_liability_strict == b.deontic_spaltung_liability_strict &&
  a.horty_power_cls == b.horty_power_cls &&
  a.horty_form_umwg_cls == b.horty_form_umwg_cls &&
  a.horty_form_umwg_delta_cost == b.horty_form_umwg_delta_cost &&
  a.horty_verjaehrung_cls == b.horty_verjaehrung_cls &&
  a.missing_evidence_mask == b.missing_evidence_mask &&
  a.missing_evidence_count == b.missing_evidence_count

theorem eqCorporateDealOutput_iff (a b : CorporateDealOutput) :
    eqCorporateDealOutput a b = true ↔ a = b := by
  cases a; cases b
  simp only [eqCorporateDealOutput, Bool.and_eq_true, beq_iff_eq, CorporateDealOutput.mk.injEq, and_assoc]

instance : DecidableEq CorporateDealOutput := fun a b =>
  if h : eqCorporateDealOutput a b = true then isTrue ((eqCorporateDealOutput_iff a b).mp h)
  else isFalse (fun heq => h ((eqCorporateDealOutput_iff a b).mpr heq))

instance : BEq CorporateDealOutput := ⟨eqCorporateDealOutput⟩

structure ClauseRewriteOutput where
  found : Bool
  action_mask : Int
  total_cost_cents : Int
  safe_corners_before : Int
  safe_corners_after : Int
  invalid_or_liable_corners_after : Int
  universally_safe_after : Bool
  deriving DecidableEq, Repr, Inhabited

def clampInt (x lo hi : Int) : Int :=
  min hi (max lo x)

def normRepKind (rk : Int) : Int :=
  if 0 ≤ rk && rk ≤ 4 then rk else 4

def normEp (x : Int) : Int :=
  if 0 ≤ x && x ≤ 3 then x else 0

def normUmwgKind (u : Int) : Int :=
  if 0 ≤ u && u ≤ 3 then u else 0

def normDate (y m d : Int) : DateYMD :=
  let cy := clampInt y 1900 2400
  let cm := clampInt m 1 12
  let cd := clampInt d 1 (daysInMonth cy cm)
  { year := cy, month := cm, day := cd }

def daysOfDate (d : DateYMD) : Int :=
  daysFromCivil d.year d.month d.day

def toYmdInt (d : DateYMD) : Int :=
  d.year * 10000 + d.month * 100 + d.day

def maxDate (a b : DateYMD) : DateYMD :=
  if daysOfDate a ≥ daysOfDate b then a else b

def bitNat (n : Nat) (b : Bool) : Nat :=
  if b then 1 <<< n else 0

def popcount5 (m : Nat) : Int :=
  (if Nat.testBit m 0 then 1 else 0) +
  (if Nat.testBit m 1 then 1 else 0) +
  (if Nat.testBit m 2 then 1 else 0) +
  (if Nat.testBit m 3 then 1 else 0) +
  (if Nat.testBit m 4 then 1 else 0)

def popcount1 (m : Nat) : Int :=
  if Nat.testBit m 0 then 1 else 0

structure CornerParamsC2 where
  enable_layer_b : Bool
  internal_duty_forbidden : Bool
  bad_faith_ep : Int
  ep_mode : Int
  has_base_authority : Bool
  prokura_49_2_real_estate_blocked : Bool
  bgb_181_blocked : Bool
  einheits_kg_170_blocked : Bool
  side_letter_defect_15_4_139 : Bool
  share_transfer_deal : Bool
  notarial_deed_present : Bool
  form_defect_15_3 : Bool
  umwg_notarial_failed : Bool
  umwg_supermajority_failed : Bool
  umwg_sonderrechte_failed : Bool
  umwg : Int
  anlagegesellschaft_asset_split : Bool
  operates_business_only_transferor : Bool
  pension_obligation_claim : Bool
  umwg_14_time_barred : Bool
  umwg_14_barred_raw : Bool
  prescr_barred_strict_203 : Bool
  prescription_time_barred : Bool
  deriving Inhabited

structure CornerResultC2 where
  safe : Bool
  powerValid : Bool
  dealValid : Bool
  spaltungLiable : Bool
  deriving DecidableEq, Repr

structure CornerSummaryC2 where
  safeCorners : Int
  powerValidCorners : Int
  dealValidCorners : Int
  spaltungLiableCorners : Int
  deriving DecidableEq, Repr, Inhabited

def evalOneCornerC2 (p : CornerParamsC2) (mask : Nat) : CornerResultC2 :=
  let c0 := Nat.testBit mask 0
  let c1 := Nat.testBit mask 1
  let c2 := Nat.testBit mask 2
  let c3 := Nat.testBit mask 3
  let c4 := Nat.testBit mask 4
  let corner_evidenz := p.enable_layer_b && p.internal_duty_forbidden &&
    ((p.bad_faith_ep == 3) || (!c0 && ((p.bad_faith_ep == 2) || (p.bad_faith_ep == 1 && p.ep_mode == 0))))
  let corner_power_valid := p.has_base_authority && !p.prokura_49_2_real_estate_blocked &&
    !p.bgb_181_blocked && !p.einheits_kg_170_blocked && !corner_evidenz
  let corner_side_letter_void :=
    if !p.side_letter_defect_15_4_139 then false
    else if p.share_transfer_deal && p.notarial_deed_present && p.enable_layer_b then c4
    else true
  let corner_form_or_umwg_void := p.form_defect_15_3 || p.umwg_notarial_failed ||
    p.umwg_supermajority_failed || p.umwg_sonderrechte_failed || corner_side_letter_void
  let corner_deal_valid := corner_power_valid && !corner_form_or_umwg_void
  let corner_internal_violation := p.internal_duty_forbidden
  let corner_spaltung_liable := (p.umwg == 2 || p.umwg == 3) &&
    ((p.anlagegesellschaft_asset_split && (p.operates_business_only_transferor || !c3)) || p.pension_obligation_claim)
  let corner_umwg_14_barred := if c1 then p.umwg_14_time_barred else p.umwg_14_barred_raw
  let corner_prescr_barred := if p.enable_layer_b && c2 then p.prescr_barred_strict_203 else p.prescription_time_barred
  let corner_time_barred := corner_prescr_barred || corner_umwg_14_barred
  let corner_safe := corner_deal_valid && !corner_internal_violation && !corner_spaltung_liable && !corner_time_barred
  { safe := corner_safe
    powerValid := corner_power_valid
    dealValid := corner_deal_valid
    spaltungLiable := corner_spaltung_liable }

def evalCornersAuxC2 (p : CornerParamsC2) : Nat → CornerSummaryC2 → CornerSummaryC2
  | 0, acc => acc
  | n + 1, acc =>
      let res := evalOneCornerC2 p n
      evalCornersAuxC2 p n
        { safeCorners := acc.safeCorners + (if res.safe then 1 else 0)
          powerValidCorners := acc.powerValidCorners + (if res.powerValid then 1 else 0)
          dealValidCorners := acc.dealValidCorners + (if res.dealValid then 1 else 0)
          spaltungLiableCorners := acc.spaltungLiableCorners + (if res.spaltungLiable then 1 else 0) }

def HORTY_SPACE_1_REPRESENTATION_POWER : List PrecedentCase :=
  [ { caseId := 101, proMask := 31, conMask := 0, verdict := .safe },
    { caseId := 102, proMask := 23, conMask := 0, verdict := .safe },
    { caseId := 103, proMask := 31, conMask := 2, verdict := .liable },
    { caseId := 104, proMask := 31, conMask := 4, verdict := .liable },
    { caseId := 105, proMask := 31, conMask := 8, verdict := .liable },
    { caseId := 106, proMask := 31, conMask := 16, verdict := .liable } ]

def HORTY_SPACE_2_FORM_AND_UMWG : List PrecedentCase :=
  [ { caseId := 201, proMask := 31, conMask := 0, verdict := .safe },
    { caseId := 202, proMask := 31, conMask := 1, verdict := .liable },
    { caseId := 203, proMask := 31, conMask := 2, verdict := .liable },
    { caseId := 204, proMask := 31, conMask := 4, verdict := .liable },
    { caseId := 205, proMask := 31, conMask := 8, verdict := .liable },
    { caseId := 206, proMask := 31, conMask := 16, verdict := .liable } ]

def HORTY_SPACE_3_VERJAEHRUNG : List PrecedentCase :=
  [ { caseId := 301, proMask := 3, conMask := 0, verdict := .safe },
    { caseId := 302, proMask := 15, conMask := 1, verdict := .liable },
    { caseId := 303, proMask := 15, conMask := 2, verdict := .liable },
    { caseId := 304, proMask := 15, conMask := 8, verdict := .liable } ]

def computePrescriptionBase (inp : CorporateDealInput) : DateYMD × DateYMD :=
  let aroseDate := normDate inp.claim_arose_year inp.claim_arose_month inp.claim_arose_day
  let knowDate := normDate inp.knowledge_year inp.knowledge_month inp.knowledge_day
  let restartedDate := normDate inp.restarted_year inp.restarted_month inp.restarted_day
  if inp.restarted_neubeginn_212 then
    (addMonthsClamped restartedDate BGB_195_REGULAR_MONTHS, restartedDate)
  else
    let reg3yDate : DateYMD := { year := max aroseDate.year knowDate.year + 3, month := 12, day := 31 }
    let max10yDate := addMonthsClamped aroseDate BGB_199_MAX_CAP_MONTHS
    let baseDate := if daysOfDate reg3yDate ≤ daysOfDate max10yDate then reg3yDate else max10yDate
    (baseDate, aroseDate)

def computePrescriptionExpiry (inp : CorporateDealInput) : DateYMD × DateYMD × Bool × Bool :=
  let basePair := computePrescriptionBase inp
  let baseDate := basePair.1
  let tolAnchor := basePair.2
  let tolStart := max 0 inp.tolling_start_days
  let tolNeg203 := max 0 inp.tolling_days_negotiation_203
  let tolLit204 := max 0 inp.litigation_tolling_days_204
  let negEndDate := normDate inp.neg_end_year inp.neg_end_month inp.neg_end_day
  let tolStartDate := addDays tolAnchor tolStart
  let validTollingStart := daysOfDate tolStartDate ≤ daysOfDate baseDate
  if validTollingStart && (tolNeg203 > 0 || tolLit204 > 0) then
    let tolledDate := addDays baseDate (tolNeg203 + tolLit204)
    if tolNeg203 > 0 then
      let ablaufDate := addMonthsClamped negEndDate BGB_203_S2_ABLAUF_MONTHS
      let ablaufActive := daysOfDate ablaufDate > daysOfDate tolledDate
      let expDate := if ablaufActive then ablaufDate else tolledDate
      (baseDate, expDate, ablaufActive, validTollingStart)
    else
      (baseDate, tolledDate, false, validTollingStart)
  else
    (baseDate, baseDate, false, validTollingStart)

def buildCornerParamsC2 (inp : CorporateDealInput) : CornerParamsC2 :=
  let txVal := max 0 inp.transaction_value_cents
  let apprThresh := max 0 inp.approval_threshold_cents
  let rk := normRepKind inp.rep_kind
  let badFaithEp := normEp inp.counterparty_bad_faith_epistemic
  let umwg := normUmwgKind inp.umwg_kind
  let yesBps := clampInt inp.vote_yes_bps 0 10000
  let confBps := clampInt inp.conflicted_shares_bps 0 10000
  let aroseDate := normDate inp.claim_arose_year inp.claim_arose_month inp.claim_arose_day
  let negEndDate := normDate inp.neg_end_year inp.neg_end_month inp.neg_end_day
  let actionDate := normDate inp.action_year inp.action_month inp.action_day
  let tolNeg203 := max 0 inp.tolling_days_negotiation_203
  let tolLit204 := max 0 inp.litigation_tolling_days_204
  let hmask := clampInt inp.holiday_mask 0 255
  let asOf := max 0 inp.as_of_ymd
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let preMopegRegime := asOf < MOPEG_EFFECTIVE_YMD
  let hasBaseAuthority := (rk == 0) || (rk == 1 && inp.joint_co_signer_present) || (rk == 2) || (rk == 3 && inp.joint_co_signer_present)
  let prokuraBlocked := (rk == 2 || rk == 3) && inp.is_real_estate_deal
  let bgb181Blocked := inp.self_dealing_181_present && !inp.self_dealing_181_exempted
  let einheitsKgBlocked := inp.einheits_kg_mode && inp.kommanditist_voted_approval && preMopegRegime
  let internalDutyForbidden := (txVal > apprThresh) && !inp.has_internal_approval
  let formDefect15_3 := inp.share_transfer_deal && !inp.notarial_deed_present
  let sideLetterDefect := (inp.share_transfer_deal || umwg > 0) && inp.informal_earnout_side_letter
  let effectiveYes := max 0 (yesBps - confBps)
  let effectiveDen := max 0 (10000 - confBps)
  let effectiveVoteBps := if effectiveDen == 0 then 0 else Int.ediv (effectiveYes * 10000) effectiveDen
  let umwgSupermajorityFailed := (umwg > 0) && (effectiveVoteBps < UMWG_SUPERMAJORITY_BPS)
  let umwgSonderrechteFailed := (umwg > 0) && inp.sonderrechte_impaired && !inp.sonderrechte_consented
  let umwgNotarialFailed := (umwg > 0) && !inp.notarial_deed_present
  let prescrRes := computePrescriptionExpiry inp
  let baseDate := prescrRes.1
  let expDate := prescrRes.2.1
  let validTollingStart := prescrRes.2.2.2
  let prescrTimeBarred := (daysOfDate expDate - daysOfDate actionDate) < 0
  let expStrict203 :=
    if validTollingStart && tolNeg203 > 0 then
      let tolledStrict := addDays baseDate (min tolNeg203 30 + tolLit204)
      let ablaufStrict := addMonthsClamped negEndDate BGB_203_S2_ABLAUF_MONTHS
      maxDate ablaufStrict tolledStrict
    else
      expDate
  let prescrBarredStrict203 := (daysOfDate expStrict203 - daysOfDate actionDate) < 0
  let umwg14Raw := addMonthsClamped aroseDate UMWG_14_CHALLENGE_MONTHS
  let umwg14Shifted := bgb193Shift umwg14Raw .declaration193 hmask
  let umwg14TimeBarred := (umwg > 0) && ((daysOfDate umwg14Shifted - daysOfDate actionDate) < 0)
  let umwg14BarredRaw := (umwg > 0) && ((daysOfDate umwg14Raw - daysOfDate actionDate) < 0)
  { enable_layer_b := inp.enable_layer_b
    internal_duty_forbidden := internalDutyForbidden
    bad_faith_ep := badFaithEp
    ep_mode := epMode
    has_base_authority := hasBaseAuthority
    prokura_49_2_real_estate_blocked := prokuraBlocked
    bgb_181_blocked := bgb181Blocked
    einheits_kg_170_blocked := einheitsKgBlocked
    side_letter_defect_15_4_139 := sideLetterDefect
    share_transfer_deal := inp.share_transfer_deal
    notarial_deed_present := inp.notarial_deed_present
    form_defect_15_3 := formDefect15_3
    umwg_notarial_failed := umwgNotarialFailed
    umwg_supermajority_failed := umwgSupermajorityFailed
    umwg_sonderrechte_failed := umwgSonderrechteFailed
    umwg := umwg
    anlagegesellschaft_asset_split := inp.anlagegesellschaft_asset_split
    operates_business_only_transferor := inp.operates_business_only_transferor
    pension_obligation_claim := inp.pension_obligation_claim
    umwg_14_time_barred := umwg14TimeBarred
    umwg_14_barred_raw := umwg14BarredRaw
    prescr_barred_strict_203 := prescrBarredStrict203
    prescription_time_barred := prescrTimeBarred }

def buildCluster2DeonticRules (inp : CorporateDealInput) : List NormRule :=
  let txVal := max 0 inp.transaction_value_cents
  let apprThresh := max 0 inp.approval_threshold_cents
  let rk := normRepKind inp.rep_kind
  let badFaithEp := normEp inp.counterparty_bad_faith_epistemic
  let umwg := normUmwgKind inp.umwg_kind
  let yesBps := clampInt inp.vote_yes_bps 0 10000
  let confBps := clampInt inp.conflicted_shares_bps 0 10000
  let aroseDate := normDate inp.claim_arose_year inp.claim_arose_month inp.claim_arose_day
  let actionDate := normDate inp.action_year inp.action_month inp.action_day
  let hmask := clampInt inp.holiday_mask 0 255
  let hasBaseAuthority := (rk == 0) || (rk == 1 && inp.joint_co_signer_present) || (rk == 2) || (rk == 3 && inp.joint_co_signer_present)
  let prokuraBlocked := (rk == 2 || rk == 3) && inp.is_real_estate_deal
  let bgb181Blocked := inp.self_dealing_181_present && !inp.self_dealing_181_exempted
  let internalDutyForbidden := (txVal > apprThresh) && !inp.has_internal_approval
  let formDefect15_3 := inp.share_transfer_deal && !inp.notarial_deed_present
  let sideLetterDefect := (inp.share_transfer_deal || umwg > 0) && inp.informal_earnout_side_letter
  let effectiveYes := max 0 (yesBps - confBps)
  let effectiveDen := max 0 (10000 - confBps)
  let effectiveVoteBps := if effectiveDen == 0 then 0 else Int.ediv (effectiveYes * 10000) effectiveDen
  let umwgSupermajorityFailed := (umwg > 0) && (effectiveVoteBps < UMWG_SUPERMAJORITY_BPS)
  let umwgSonderrechteFailed := (umwg > 0) && inp.sonderrechte_impaired && !inp.sonderrechte_consented
  let umwgNotarialFailed := (umwg > 0) && !inp.notarial_deed_present
  let anlageTriggered := (umwg == 2 || umwg == 3) && inp.anlagegesellschaft_asset_split && inp.operates_business_only_transferor
  let prescrRes := computePrescriptionExpiry inp
  let expDate := prescrRes.2.1
  let prescrTimeBarred := (daysOfDate expDate - daysOfDate actionDate) < 0
  let umwg14Raw := addMonthsClamped aroseDate UMWG_14_CHALLENGE_MONTHS
  let umwg14Shifted := bgb193Shift umwg14Raw .declaration193 hmask
  let umwg14TimeBarred := (umwg > 0) && ((daysOfDate umwg14Shifted - daysOfDate actionDate) < 0)
  let einheitsVote := inp.einheits_kg_mode && inp.kommanditist_voted_approval
  let r6PremKind : Int := if internalDutyForbidden then badFaithEp else 0
  [ { ruleId := 1
      modality := .power
      targetAction := ACT_BIND_EXTERNAL
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if hasBaseAuthority then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 2
      modality := .forbidden
      targetAction := ACT_BIND_EXTERNAL
      priorityRank := 2500
      defeats := [1]
      isContestedBridge := false
      premise := if prokuraBlocked then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 3
      modality := .forbidden
      targetAction := ACT_BIND_EXTERNAL
      priorityRank := 2500
      defeats := [1]
      isContestedBridge := false
      premise := if bgb181Blocked then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 4
      modality := .forbidden
      targetAction := ACT_BIND_EXTERNAL
      priorityRank := 2500
      defeats := [1]
      isContestedBridge := false
      premise := if einheitsVote then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 20231231 },
    { ruleId := 5
      modality := .power
      targetAction := ACT_BIND_EXTERNAL
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if einheitsVote then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 20240101
      validToYmd := 99991231 },
    { ruleId := 6
      modality := .forbidden
      targetAction := ACT_BIND_EXTERNAL
      priorityRank := 2500
      defeats := [1]
      isContestedBridge := false
      premise := EpistemicVal.ofInts r6PremKind 0 0
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerBRichterrecht
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 7
      modality := .forbidden
      targetAction := ACT_INTERNAL_DUTY
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if internalDutyForbidden then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 8
      modality := .liability
      targetAction := ACT_INTERNAL_DUTY
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if internalDutyForbidden then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 9
      modality := .forbidden
      targetAction := ACT_FORM_AND_UMWG
      priorityRank := 2500
      defeats := [14]
      isContestedBridge := false
      premise := if formDefect15_3 || umwgNotarialFailed then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 10
      modality := .forbidden
      targetAction := ACT_FORM_AND_UMWG
      priorityRank := 2500
      defeats := [14]
      isContestedBridge := false
      premise := if sideLetterDefect then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 11
      modality := .forbidden
      targetAction := ACT_FORM_AND_UMWG
      priorityRank := 2500
      defeats := [14]
      isContestedBridge := false
      premise := if umwgSupermajorityFailed || umwgSonderrechteFailed then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 12
      modality := .liability
      targetAction := ACT_CLAIM_ENFORCE
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if anlageTriggered || ((umwg == 2 || umwg == 3) && inp.pension_obligation_claim) then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 13
      modality := .forbidden
      targetAction := ACT_CLAIM_ENFORCE
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if prescrTimeBarred || umwg14TimeBarred then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 14
      modality := .permitted
      targetAction := ACT_FORM_AND_UMWG
      priorityRank := 500
      defeats := []
      isContestedBridge := false
      premise := if inp.charter_waives_notarial_or_mandatory then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerCContract
      validFromYmd := 0
      validToYmd := 99991231 } ]

def evalCorporateDeal2026 (inp : CorporateDealInput) : CorporateDealOutput :=
  let txVal := max 0 inp.transaction_value_cents
  let apprThresh := max 0 inp.approval_threshold_cents
  let rk := normRepKind inp.rep_kind
  let badFaithEp := normEp inp.counterparty_bad_faith_epistemic
  let umwg := normUmwgKind inp.umwg_kind
  let yesBps := clampInt inp.vote_yes_bps 0 10000
  let confBps := clampInt inp.conflicted_shares_bps 0 10000
  let spaltUnitCents := max 0 inp.spaltung_operating_unit_cents
  let aroseDate := normDate inp.claim_arose_year inp.claim_arose_month inp.claim_arose_day
  let actionDate := normDate inp.action_year inp.action_month inp.action_day
  let tolNeg203 := max 0 inp.tolling_days_negotiation_203
  let tolLit204 := max 0 inp.litigation_tolling_days_204
  let hmask := clampInt inp.holiday_mask 0 255
  let asOf := max 0 inp.as_of_ymd
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let pre_mopeg_regime := asOf < MOPEG_EFFECTIVE_YMD

  let has_base_authority := (rk == 0) || (rk == 1 && inp.joint_co_signer_present) || (rk == 2) || (rk == 3 && inp.joint_co_signer_present)
  let prokura_49_2_real_estate_blocked := (rk == 2 || rk == 3) && inp.is_real_estate_deal
  let bgb_181_blocked := inp.self_dealing_181_present && !inp.self_dealing_181_exempted
  let einheits_kg_170_blocked := inp.einheits_kg_mode && inp.kommanditist_voted_approval && pre_mopeg_regime
  let internal_duty_forbidden := (txVal > apprThresh) && !inp.has_internal_approval
  let evidenz_abuse_strict := inp.enable_layer_b && internal_duty_forbidden && (badFaithEp == 3)
  let external_power_valid := has_base_authority && !prokura_49_2_real_estate_blocked &&
    !bgb_181_blocked && !einheits_kg_170_blocked && !evidenz_abuse_strict
  let valid_yet_forbidden_trap := external_power_valid && internal_duty_forbidden

  let form_defect_15_3 := inp.share_transfer_deal && !inp.notarial_deed_present
  let side_letter_defect_15_4_139 := (inp.share_transfer_deal || umwg > 0) && inp.informal_earnout_side_letter
  let effectiveYes := max 0 (yesBps - confBps)
  let effective_vote_denominator_bps := max 0 (10000 - confBps)
  let effective_vote_bps := if effective_vote_denominator_bps == 0 then 0 else Int.ediv (effectiveYes * 10000) effective_vote_denominator_bps
  let umwg_supermajority_failed := (umwg > 0) && (effective_vote_bps < UMWG_SUPERMAJORITY_BPS)
  let umwg_sonderrechte_failed := (umwg > 0) && inp.sonderrechte_impaired && !inp.sonderrechte_consented
  let umwg_notarial_failed := (umwg > 0) && !inp.notarial_deed_present
  let is_rechtsgrundverweisung_125 := (umwg == 2 || umwg == 3)
  let is_rechtsfolgenverweisung_134_3 := (umwg == 2 || umwg == 3) && inp.anlagegesellschaft_asset_split
  let anlagegesellschaft_134_triggered := (umwg == 2 || umwg == 3) && inp.anlagegesellschaft_asset_split && inp.operates_business_only_transferor
  let umwg_liability_years : Int := if (umwg != 2 && umwg != 3) then 0 else if inp.pension_obligation_claim then UMWG_133_PENSION_YEARS else UMWG_133_STANDARD_YEARS
  let spaltung_liability_exposure_cents :=
    if anlagegesellschaft_134_triggered || ((umwg == 2 || umwg == 3) && inp.pension_obligation_claim) then spaltUnitCents else 0
  let deal_valid_strict := external_power_valid && !form_defect_15_3 && !side_letter_defect_15_4_139 &&
    !umwg_notarial_failed && !umwg_supermajority_failed && !umwg_sonderrechte_failed

  let prescrRes := computePrescriptionExpiry inp
  let baseDate := prescrRes.1
  let expDate := prescrRes.2.1
  let ablaufhemmung_203_s2_active := prescrRes.2.2.1
  let validTollingStart := prescrRes.2.2.2
  let prescription_base_expiry_ymd := toYmdInt baseDate
  let prescription_expiry_ymd := toYmdInt expDate
  let prescription_margin_days := daysOfDate expDate - daysOfDate actionDate
  let prescription_time_barred := prescription_margin_days < 0

  let umwg14Raw := addMonthsClamped aroseDate UMWG_14_CHALLENGE_MONTHS
  let umwg14Shifted := bgb193Shift umwg14Raw .declaration193 hmask
  let umwg_14_raw_deadline_ymd := if umwg > 0 then toYmdInt umwg14Raw else 0
  let umwg_14_shifted_deadline_ymd := if umwg > 0 then toYmdInt umwg14Shifted else 0
  let umwg_14_bgb193_shift_days := if umwg > 0 then daysOfDate umwg14Shifted - daysOfDate umwg14Raw else 0
  let umwg_14_margin_days := if umwg > 0 then daysOfDate umwg14Shifted - daysOfDate actionDate else 0
  let umwg_14_time_barred := (umwg > 0) && (umwg_14_margin_days < 0)

  let cParams := buildCornerParamsC2 inp
  let cSummary := evalCornersAuxC2 cParams 32
    { safeCorners := 0, powerValidCorners := 0, dealValidCorners := 0, spaltungLiableCorners := 0 }
  let universally_safe_all_32_corners := cSummary.safeCorners == 32

  let rules := buildCluster2DeonticRules inp
  let dInp : DeonticQueryInput :=
    { rules := rules
      doAction := ACT_FORM_AND_UMWG
      omitAction := ACT_OMIT_DEAL
      contestedDimK := 0
      epistemicMode := EpistemicMode.ofInt epMode
      asOfYmd := Int.toNat asOf
      enableLayerB := inp.enable_layer_b
      enableLayerC := inp.enable_layer_c }
  let dOut := evalDeonticQuery dInp
  let dCtx := EvalContext.ofInput dInp
  let r0Out := dOut.ruleOutcomes.getD 0 .notTriggered
  let r13Out := dOut.ruleOutcomes.getD 13 .notTriggered
  let deontic_external_power_strict := r0Out == .undefeated
  let deontic_external_power_possible := (r0Out == .contestedSurvival) || (r0Out == .undefeated)
  let charter_clause_defeated_by_statute := r13Out == .defeated
  let intSt := evalDeonticActionCtx dCtx rules ACT_INTERNAL_DUTY
  let formSt := evalDeonticActionCtx dCtx rules ACT_FORM_AND_UMWG
  let claimSt := evalDeonticActionCtx dCtx rules ACT_CLAIM_ENFORCE
  let deontic_internal_forbidden_strict := intSt.strictForbidden
  let deontic_deal_invalid_strict := formSt.strictForbidden
  let deontic_spaltung_liability_strict := claimSt.strictLiability

  let h1Pro :=
    bitNat 0 has_base_authority +
    bitNat 1 (!inp.is_real_estate_deal || rk == 0 || rk == 1) +
    bitNat 2 (!inp.self_dealing_181_present || inp.self_dealing_181_exempted) +
    bitNat 3 (badFaithEp == 0) +
    bitNat 4 (!inp.einheits_kg_mode || !inp.kommanditist_voted_approval || !pre_mopeg_regime)
  let h1Con :=
    bitNat 0 (!has_base_authority) +
    bitNat 1 prokura_49_2_real_estate_blocked +
    bitNat 2 bgb_181_blocked +
    bitNat 3 evidenz_abuse_strict +
    bitNat 4 einheits_kg_170_blocked
  let h1 := evalHortyQuery HORTY_SPACE_1_REPRESENTATION_POWER h1Pro h1Con

  let h2Pro :=
    bitNat 0 (inp.notarial_deed_present || (!inp.share_transfer_deal && umwg == 0)) +
    bitNat 1 (!inp.informal_earnout_side_letter || (!inp.share_transfer_deal && umwg == 0)) +
    bitNat 2 (umwg == 0 || effective_vote_bps >= UMWG_SUPERMAJORITY_BPS) +
    bitNat 3 (umwg == 0 || !inp.sonderrechte_impaired || inp.sonderrechte_consented) +
    bitNat 4 (!anlagegesellschaft_134_triggered && !((umwg == 2 || umwg == 3) && inp.pension_obligation_claim))
  let h2Con :=
    bitNat 0 (form_defect_15_3 || umwg_notarial_failed) +
    bitNat 1 side_letter_defect_15_4_139 +
    bitNat 2 umwg_supermajority_failed +
    bitNat 3 umwg_sonderrechte_failed +
    bitNat 4 anlagegesellschaft_134_triggered
  let h2 := evalHortyQuery HORTY_SPACE_2_FORM_AND_UMWG h2Pro h2Con

  let h3Pro :=
    bitNat 0 (!prescription_time_barred) +
    bitNat 1 (!umwg_14_time_barred) +
    bitNat 2 ((tolNeg203 > 0 || tolLit204 > 0) && validTollingStart) +
    bitNat 3 inp.restarted_neubeginn_212
  let h3Con :=
    bitNat 0 prescription_time_barred +
    bitNat 1 umwg_14_time_barred +
    bitNat 2 ((tolNeg203 > 0 || tolLit204 > 0) && !validTollingStart) +
    bitNat 3 ((umwg == 2 || umwg == 3) && inp.pension_obligation_claim)
  let h3 := evalHortyQuery HORTY_SPACE_3_VERJAEHRUNG h3Pro h3Con

  let missing_evidence_mask_nat : Nat :=
    bitNat 0 (internal_duty_forbidden && (badFaithEp == 1))
  let missing_evidence_count := popcount1 missing_evidence_mask_nat

  { has_base_authority := has_base_authority
    prokura_49_2_real_estate_blocked := prokura_49_2_real_estate_blocked
    bgb_181_blocked := bgb_181_blocked
    einheits_kg_170_blocked := einheits_kg_170_blocked
    evidenz_abuse_strict := evidenz_abuse_strict
    external_power_valid := external_power_valid
    internal_duty_forbidden := internal_duty_forbidden
    valid_yet_forbidden_trap := valid_yet_forbidden_trap
    form_defect_15_3 := form_defect_15_3
    side_letter_defect_15_4_139 := side_letter_defect_15_4_139
    effective_vote_bps := effective_vote_bps
    effective_vote_denominator_bps := effective_vote_denominator_bps
    umwg_supermajority_failed := umwg_supermajority_failed
    umwg_sonderrechte_failed := umwg_sonderrechte_failed
    umwg_notarial_failed := umwg_notarial_failed
    is_rechtsgrundverweisung_125 := is_rechtsgrundverweisung_125
    is_rechtsfolgenverweisung_134_3 := is_rechtsfolgenverweisung_134_3
    anlagegesellschaft_134_triggered := anlagegesellschaft_134_triggered
    umwg_liability_years := umwg_liability_years
    spaltung_liability_exposure_cents := spaltung_liability_exposure_cents
    deal_valid_strict := deal_valid_strict
    pre_mopeg_regime := pre_mopeg_regime
    charter_clause_defeated_by_statute := charter_clause_defeated_by_statute
    prescription_base_expiry_ymd := prescription_base_expiry_ymd
    prescription_expiry_ymd := prescription_expiry_ymd
    prescription_margin_days := prescription_margin_days
    prescription_time_barred := prescription_time_barred
    ablaufhemmung_203_s2_active := ablaufhemmung_203_s2_active
    umwg_14_raw_deadline_ymd := umwg_14_raw_deadline_ymd
    umwg_14_shifted_deadline_ymd := umwg_14_shifted_deadline_ymd
    umwg_14_bgb193_shift_days := umwg_14_bgb193_shift_days
    umwg_14_margin_days := umwg_14_margin_days
    umwg_14_time_barred := umwg_14_time_barred
    safe_corners_count := cSummary.safeCorners
    power_valid_corners_count := cSummary.powerValidCorners
    deal_valid_corners_count := cSummary.dealValidCorners
    spaltung_liable_corners_count := cSummary.spaltungLiableCorners
    universally_safe_all_32_corners := universally_safe_all_32_corners
    deontic_external_power_strict := deontic_external_power_strict
    deontic_external_power_possible := deontic_external_power_possible
    deontic_internal_forbidden_strict := deontic_internal_forbidden_strict
    deontic_deal_invalid_strict := deontic_deal_invalid_strict
    deontic_spaltung_liability_strict := deontic_spaltung_liability_strict
    horty_power_cls := h1.classification.toInt
    horty_form_umwg_cls := h2.classification.toInt
    horty_form_umwg_delta_cost := Int.ofNat h2.deltaCost
    horty_verjaehrung_cls := h3.classification.toInt
    missing_evidence_mask := Int.ofNat missing_evidence_mask_nat
    missing_evidence_count := missing_evidence_count }

def patchInputC2 (inp : CorporateDealInput) (mask : Nat) : CorporateDealInput :=
  let inp0 := if Nat.testBit mask 0 then { inp with notarial_deed_present := true } else inp
  let inp1 := if Nat.testBit mask 1 then
      { inp0 with
        has_internal_approval := true
        joint_co_signer_present := true
        vote_yes_bps := 10000
        sonderrechte_consented := true }
    else inp0
  let inp2 := if Nat.testBit mask 2 then { inp1 with informal_earnout_side_letter := false } else inp1
  let inp3 := if Nat.testBit mask 3 then
      { inp2 with
        self_dealing_181_exempted := true
        pension_obligation_claim := false }
    else inp2
  if Nat.testBit mask 4 then
    { inp3 with
      anlagegesellschaft_asset_split := false
      operates_business_only_transferor := false }
  else inp3

def maskCostCentsC2 (mask : Nat) : Int :=
  (if Nat.testBit mask 0 then 400000 else 0) +
  (if Nat.testBit mask 1 then 250000 else 0) +
  (if Nat.testBit mask 2 then 150000 else 0) +
  (if Nat.testBit mask 3 then 600000 else 0) +
  (if Nat.testBit mask 4 then 900000 else 0)

def evalCornerSummaryOnlyC2 (inp : CorporateDealInput) : CornerSummaryC2 :=
  evalCornersAuxC2 (buildCornerParamsC2 inp) 32
    { safeCorners := 0, powerValidCorners := 0, dealValidCorners := 0, spaltungLiableCorners := 0 }

structure SynthCandC2 where
  mask : Nat
  cost : Int
  pop : Int
  summary : CornerSummaryC2
  deriving DecidableEq, Repr

def betterSynthCandC2 (a b : SynthCandC2) : Bool :=
  a.cost < b.cost ||
  (a.cost == b.cost && (a.pop < b.pop || (a.pop == b.pop && a.mask < b.mask)))

def searchSynthAuxC2 (inp : CorporateDealInput) : List Nat → Option SynthCandC2 → Option SynthCandC2
  | [], best? => best?
  | m :: ms, best? =>
      let sum := evalCornerSummaryOnlyC2 (patchInputC2 inp m)
      if sum.safeCorners == 32 then
        let cand : SynthCandC2 :=
          { mask := m, cost := maskCostCentsC2 m, pop := popcount5 m, summary := sum }
        let nextBest :=
          match best? with
          | none => some cand
          | some cur => if betterSynthCandC2 cand cur then some cand else some cur
        searchSynthAuxC2 inp ms nextBest
      else
        searchSynthAuxC2 inp ms best?

def synthesizeClauseRewriteC2 (inp : CorporateDealInput) : ClauseRewriteOutput :=
  let baseSum := evalCornerSummaryOnlyC2 inp
  match searchSynthAuxC2 inp (List.range 32) none with
  | some best =>
      { found := true
        action_mask := Int.ofNat best.mask
        total_cost_cents := best.cost
        safe_corners_before := baseSum.safeCorners
        safe_corners_after := best.summary.safeCorners
        invalid_or_liable_corners_after := 32 - best.summary.safeCorners
        universally_safe_after := best.summary.safeCorners == 32 }
  | none =>
      { found := false
        action_mask := 0
        total_cost_cents := 0
        safe_corners_before := baseSum.safeCorners
        safe_corners_after := baseSum.safeCorners
        invalid_or_liable_corners_after := 32 - baseSum.safeCorners
        universally_safe_after := baseSum.safeCorners == 32 }

-- =========================================================================
-- Universal Kernel Theorems (>= 12) + Nicht-Leerheit Precondition Witness
-- =========================================================================

private theorem getD_0_map_14
    (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10 a11 a12 a13 : α) (f : α → β) (d : β) :
    ([a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13].map f).getD 0 d = f a0 :=
  rfl

private theorem getD_13_map_14
    (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10 a11 a12 a13 : α) (f : α → β) (d : β) :
    ([a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13].map f).getD 13 d = f a13 :=
  rfl

private theorem ediv_bounds_c2 (x k : Int) (hk : 0 < k) :
    k * Int.ediv x k ≤ x ∧ x < k * Int.ediv x k + k := by
  have h1 : k * Int.ediv x k + Int.emod x k = x := Int.ediv_add_emod x k
  have h2 : 0 ≤ Int.emod x k := Int.emod_nonneg x (Int.ne_of_gt hk)
  have h3 : Int.emod x k < k := Int.emod_lt_of_pos x hk
  omega

private theorem doy_bounds_c2 (doe : Int) (hdoe : 0 ≤ doe ∧ doe < 146097) :
    let numYoe := doe - Int.ediv doe 1460 + Int.ediv doe 36524 - Int.ediv doe 146096
    let yoe := Int.ediv numYoe 365
    let doy := doe - (365 * yoe + Int.ediv yoe 4 - Int.ediv yoe 100)
    0 ≤ doy ∧ doy < 366 := by
  intro numYoe yoe doy
  have hb1 := ediv_bounds_c2 doe 1460 (by omega)
  have hb2 := ediv_bounds_c2 doe 36524 (by omega)
  have hb3 := ediv_bounds_c2 doe 146096 (by omega)
  have hb4 := ediv_bounds_c2 numYoe 365 (by omega)
  have hyoe : 0 ≤ yoe ∧ yoe < 400 := by omega
  have hb5 := ediv_bounds_c2 yoe 4 (by omega)
  have hb6 := ediv_bounds_c2 yoe 100 (by omega)
  have h1 : Int.ediv yoe 100 ≤ Int.ediv doe 36524 := by omega
  have h2 : Int.ediv yoe 4 ≤ Int.ediv doe 1460 := by omega
  have h3 : Int.ediv doe 1460 - Int.ediv yoe 4 ≤ 1 := by omega
  have h4 : Int.ediv doe 36524 - Int.ediv yoe 100 ≤ 1 := by omega
  omega

private theorem daysFromCivil_civilFromDays_c2 (z : Int) :
    let dt := civilFromDays z
    daysFromCivil dt.year dt.month dt.day = z := by
  intro dt
  let z' := z + 719468
  let era := Int.ediv z' 146097
  let doe := z' - era * 146097
  have hb0 := ediv_bounds_c2 z' 146097 (by omega)
  have hdoe : 0 ≤ doe ∧ doe < 146097 := by omega
  let numYoe := doe - Int.ediv doe 1460 + Int.ediv doe 36524 - Int.ediv doe 146096
  let yoe := Int.ediv numYoe 365
  have hb1 := ediv_bounds_c2 doe 1460 (by omega)
  have hb2 := ediv_bounds_c2 doe 36524 (by omega)
  have hb3 := ediv_bounds_c2 doe 146096 (by omega)
  have hb4 := ediv_bounds_c2 numYoe 365 (by omega)
  have hyoe : 0 ≤ yoe ∧ yoe < 400 := by omega
  let doy := doe - (365 * yoe + Int.ediv yoe 4 - Int.ediv yoe 100)
  have hdoy : 0 ≤ doy ∧ doy < 366 := doy_bounds_c2 doe hdoe
  let mp := Int.ediv (5 * doy + 2) 153
  have hb7 := ediv_bounds_c2 (5 * doy + 2) 153 (by omega)
  have hmp : 0 ≤ mp ∧ mp < 12 := by omega
  let d := doy - Int.ediv (153 * mp + 2) 5 + 1
  let m := mp + (if mp < 10 then 3 else -9)
  let yFinal := yoe + era * 400 + (if m ≤ 2 then 1 else 0)
  have hdt : dt = { year := yFinal, month := m, day := d } := rfl
  rw [hdt]
  dsimp [daysFromCivil]
  have hy' : (if m ≤ 2 then yFinal - 1 else yFinal) = era * 400 + yoe := by
    dsimp [yFinal]; split <;> omega
  rw [hy']
  have hb8 := ediv_bounds_c2 (era * 400 + yoe) 400 (by omega)
  have hera' : Int.ediv (era * 400 + yoe) 400 = era := by omega
  rw [hera']
  have hmAdj : m + (if m > 2 then -3 else 9) = mp := by
    dsimp [m]; split <;> omega
  rw [hmAdj]
  have hdoy_back : Int.ediv (153 * mp + 2) 5 + d - 1 = doy := by
    dsimp [d]; omega
  rw [hdoy_back]
  have hsimp : era * 400 + yoe - era * 400 = yoe := by omega
  rw [hsimp]
  omega

private theorem daysOfDate_addDays (d : DateYMD) (delta : Int) :
    daysOfDate (addDays d delta) = daysOfDate d + delta := by
  dsimp [daysOfDate, addDays]
  exact daysFromCivil_civilFromDays_c2 (daysFromCivil d.year d.month d.day + delta)

private theorem evalCornersAuxC2_safe_zero_of_all_false
    (p : CornerParamsC2) (h : ∀ m, (evalOneCornerC2 p m).safe = false) :
    ∀ n acc, (evalCornersAuxC2 p n acc).safeCorners = acc.safeCorners := by
  intro n
  induction n with
  | zero => intro acc; rfl
  | succ k ih =>
      intro acc
      unfold evalCornersAuxC2
      rw [ih]
      simp [h k]

private theorem evalCornersAuxC2_powerValid_32_of_all_true
    (p : CornerParamsC2) (h : ∀ m, m < 32 → (evalOneCornerC2 p m).powerValid = true) :
    ∀ n acc, n ≤ 32 → (evalCornersAuxC2 p n acc).powerValidCorners = acc.powerValidCorners + Int.ofNat n := by
  intro n
  induction n with
  | zero => intro acc _; simp [evalCornersAuxC2]
  | succ k ih =>
      intro acc hk
      unfold evalCornersAuxC2
      have hp : (evalOneCornerC2 p k).powerValid = true := h k (by omega)
      rw [ih _ (by omega)]
      simp only [hp, ↓reduceIte]
      have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hSucc]
      omega

private theorem evalCornersAuxC2_safe_le_powerValid
    (p : CornerParamsC2) :
    ∀ n acc,
      acc.safeCorners ≤ acc.powerValidCorners →
      (evalCornersAuxC2 p n acc).safeCorners ≤ (evalCornersAuxC2 p n acc).powerValidCorners := by
  intro n
  induction n with
  | zero => intro acc h; exact h
  | succ k ih =>
      intro acc h
      unfold evalCornersAuxC2
      apply ih
      have hImp : (evalOneCornerC2 p k).safe = true → (evalOneCornerC2 p k).powerValid = true := by
        unfold evalOneCornerC2
        simp only [Bool.and_eq_true]
        intro hS
        exact hS.1.1.1.1
      cases hs : (evalOneCornerC2 p k).safe <;> cases hp : (evalOneCornerC2 p k).powerValid
      · simp [hs, hp]; exact h
      · simp [hs, hp]; omega
      · exact absurd (hImp hs) (by simp [hp])
      · simp [hs, hp]; omega

private theorem evalCornersAuxC2_safe_le_dealValid
    (p : CornerParamsC2) :
    ∀ n acc,
      acc.safeCorners ≤ acc.dealValidCorners →
      (evalCornersAuxC2 p n acc).safeCorners ≤ (evalCornersAuxC2 p n acc).dealValidCorners := by
  intro n
  induction n with
  | zero => intro acc h; exact h
  | succ k ih =>
      intro acc h
      unfold evalCornersAuxC2
      apply ih
      have hImp : (evalOneCornerC2 p k).safe = true → (evalOneCornerC2 p k).dealValid = true := by
        unfold evalOneCornerC2
        simp only [Bool.and_eq_true]
        intro hS
        exact hS.1.1.1
      cases hs : (evalOneCornerC2 p k).safe <;> cases hd : (evalOneCornerC2 p k).dealValid
      · simp [hs, hd]; exact h
      · simp [hs, hd]; omega
      · exact absurd (hImp hs) (by simp [hd])
      · simp [hs, hd]; omega

private theorem evalCornersAuxC2_safe_spalt_bounds
    (p : CornerParamsC2) :
    ∀ n acc,
      0 ≤ acc.safeCorners →
      0 ≤ acc.spaltungLiableCorners →
      (evalCornersAuxC2 p n acc).safeCorners + (evalCornersAuxC2 p n acc).spaltungLiableCorners ≤
        acc.safeCorners + acc.spaltungLiableCorners + Int.ofNat n ∧
      0 ≤ (evalCornersAuxC2 p n acc).spaltungLiableCorners := by
  intro n
  induction n with
  | zero =>
      intro acc _ hSp
      unfold evalCornersAuxC2
      have hZ : Int.ofNat 0 = 0 := rfl
      rw [hZ]
      omega
  | succ k ih =>
      intro acc hS hSp
      unfold evalCornersAuxC2
      have hDisjoint : ¬ ((evalOneCornerC2 p k).safe = true ∧ (evalOneCornerC2 p k).spaltungLiable = true) := by
        unfold evalOneCornerC2
        intro ⟨h1, h2⟩
        dsimp only at h1 h2
        rw [h2] at h1
        simp at h1
      have hS' : 0 ≤ acc.safeCorners + (if (evalOneCornerC2 p k).safe then 1 else 0) := by
        cases (evalOneCornerC2 p k).safe <;> simp <;> omega
      have hSp' : 0 ≤ acc.spaltungLiableCorners + (if (evalOneCornerC2 p k).spaltungLiable then 1 else 0) := by
        cases (evalOneCornerC2 p k).spaltungLiable <;> simp <;> omega
      have hStep := ih
        { safeCorners := acc.safeCorners + (if (evalOneCornerC2 p k).safe then 1 else 0)
          powerValidCorners := acc.powerValidCorners + (if (evalOneCornerC2 p k).powerValid then 1 else 0)
          dealValidCorners := acc.dealValidCorners + (if (evalOneCornerC2 p k).dealValid then 1 else 0)
          spaltungLiableCorners := acc.spaltungLiableCorners + (if (evalOneCornerC2 p k).spaltungLiable then 1 else 0) }
        hS' hSp'
      dsimp only at hStep
      have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hSucc]
      cases hs : (evalOneCornerC2 p k).safe <;> cases hsp : (evalOneCornerC2 p k).spaltungLiable
      · simp only [hs, hsp, Bool.false_eq_true, ↓reduceIte] at hStep ⊢; omega
      · simp only [hs, hsp, Bool.false_eq_true, ↓reduceIte] at hStep ⊢; omega
      · simp only [hs, hsp, Bool.false_eq_true, ↓reduceIte] at hStep ⊢; omega
      · exact False.elim (hDisjoint ⟨hs, hsp⟩)

private theorem evalCornersAuxC2_upper_bounds
    (p : CornerParamsC2) :
    ∀ n acc,
      (evalCornersAuxC2 p n acc).safeCorners ≤ acc.safeCorners + Int.ofNat n ∧
      (evalCornersAuxC2 p n acc).powerValidCorners ≤ acc.powerValidCorners + Int.ofNat n ∧
      (evalCornersAuxC2 p n acc).dealValidCorners ≤ acc.dealValidCorners + Int.ofNat n := by
  intro n
  induction n with
  | zero =>
      intro acc
      unfold evalCornersAuxC2
      have hZ : Int.ofNat 0 = 0 := rfl
      rw [hZ]
      omega
  | succ k ih =>
      intro acc
      unfold evalCornersAuxC2
      have hStep := ih
        { safeCorners := acc.safeCorners + (if (evalOneCornerC2 p k).safe then 1 else 0)
          powerValidCorners := acc.powerValidCorners + (if (evalOneCornerC2 p k).powerValid then 1 else 0)
          dealValidCorners := acc.dealValidCorners + (if (evalOneCornerC2 p k).dealValid then 1 else 0)
          spaltungLiableCorners := acc.spaltungLiableCorners + (if (evalOneCornerC2 p k).spaltungLiable then 1 else 0) }
      dsimp only at hStep
      have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hSucc]
      cases (evalOneCornerC2 p k).safe <;> cases (evalOneCornerC2 p k).powerValid <;> cases (evalOneCornerC2 p k).dealValid <;>
        simp only [Bool.false_eq_true, ↓reduceIte] at hStep ⊢ <;> omega

private theorem evalCornersAuxC2_safe32_implies_all
    (p : CornerParamsC2)
    (h32 : (evalCornersAuxC2 p 32 { safeCorners := 0, powerValidCorners := 0, dealValidCorners := 0, spaltungLiableCorners := 0 }).safeCorners = 32) :
    ∀ m, m < 32 → (evalOneCornerC2 p m).safe = true := by
  have hGen : ∀ n acc,
      (evalCornersAuxC2 p n acc).safeCorners = acc.safeCorners + Int.ofNat n →
      ∀ m, m < n → (evalOneCornerC2 p m).safe = true := by
    intro n
    induction n with
    | zero => intro acc _ m hm; omega
    | succ k ih =>
        intro acc hEq m hm
        unfold evalCornersAuxC2 at hEq
        have hUb := (evalCornersAuxC2_upper_bounds p k
          { safeCorners := acc.safeCorners + (if (evalOneCornerC2 p k).safe then 1 else 0)
            powerValidCorners := acc.powerValidCorners + (if (evalOneCornerC2 p k).powerValid then 1 else 0)
            dealValidCorners := acc.dealValidCorners + (if (evalOneCornerC2 p k).dealValid then 1 else 0)
            spaltungLiableCorners := acc.spaltungLiableCorners + (if (evalOneCornerC2 p k).spaltungLiable then 1 else 0) }).1
        dsimp only at hUb
        have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
        have hSafeK : (evalOneCornerC2 p k).safe = true := by
          cases hs : (evalOneCornerC2 p k).safe
          · simp [hs] at hUb hEq; omega
          · rfl
        have hSub : (evalCornersAuxC2 p k
            { safeCorners := acc.safeCorners + (if (evalOneCornerC2 p k).safe then 1 else 0)
              powerValidCorners := acc.powerValidCorners + (if (evalOneCornerC2 p k).powerValid then 1 else 0)
              dealValidCorners := acc.dealValidCorners + (if (evalOneCornerC2 p k).dealValid then 1 else 0)
              spaltungLiableCorners := acc.spaltungLiableCorners + (if (evalOneCornerC2 p k).spaltungLiable then 1 else 0) }).safeCorners =
            (acc.safeCorners + (if (evalOneCornerC2 p k).safe then 1 else 0)) + Int.ofNat k := by
          simp only [hSafeK, ↓reduceIte] at hEq ⊢
          omega
        by_cases hmk : m = k
        · rw [hmk]; exact hSafeK
        · exact ih _ hSub m (by omega)
  exact hGen 32 { safeCorners := 0, powerValidCorners := 0, dealValidCorners := 0, spaltungLiableCorners := 0 } h32

-- Theorem 1: Hohfeldian Valid-Yet-Forbidden Trap (GmbHG § 37(2) vs §§ 37(1), 43(2))
theorem hohfeldian_valid_yet_forbidden_trap
    (inp : CorporateDealInput)
    (hrk : inp.rep_kind = 0)
    (hno181 : inp.self_dealing_181_present = false)
    (hnoekg : inp.einheits_kg_mode = false)
    (hnobf : inp.counterparty_bad_faith_epistemic = 0)
    (hexceeds : max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents)
    (hnoappr : inp.has_internal_approval = false)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalCorporateDeal2026 inp).external_power_valid = true ∧
    (evalCorporateDeal2026 inp).internal_duty_forbidden = true ∧
    (evalCorporateDeal2026 inp).valid_yet_forbidden_trap = true ∧
    (evalCorporateDeal2026 inp).deontic_external_power_strict = true ∧
    (evalCorporateDeal2026 inp).deontic_internal_forbidden_strict = true ∧
    (evalCorporateDeal2026 inp).universally_safe_all_32_corners = false := by
  dsimp [evalCorporateDeal2026]
  have hRk : normRepKind inp.rep_kind = 0 := by simp [hrk, normRepKind]
  have hBf : normEp inp.counterparty_bad_faith_epistemic = 0 := by simp [hnobf, normEp]
  have hInt : (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) = true := by
    simp [hexceeds, hnoappr]
  have hBaseAuth : ((normRepKind inp.rep_kind == 0) || (normRepKind inp.rep_kind == 1 && inp.joint_co_signer_present) ||
      (normRepKind inp.rep_kind == 2) || (normRepKind inp.rep_kind == 3 && inp.joint_co_signer_present)) = true := by
    rw [hRk]; rfl
  have hProk : ((normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3) && inp.is_real_estate_deal) = false := by
    rw [hRk]; rfl
  have h181 : (inp.self_dealing_181_present && !inp.self_dealing_181_exempted) = false := by
    simp [hno181]
  have hEkg : (inp.einheits_kg_mode && inp.kommanditist_voted_approval && decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD)) = false := by
    simp [hnoekg]
  have hEv : (inp.enable_layer_b && (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) &&
      (normEp inp.counterparty_bad_faith_epistemic == 3)) = false := by
    rw [hBf]; simp
  have hCornerSafe0 : ∀ m, (evalOneCornerC2 (buildCornerParamsC2 inp) m).safe = false := by
    intro m
    unfold evalOneCornerC2 buildCornerParamsC2
    simp only [hInt, Bool.not_true, Bool.and_false, Bool.false_and]
  have hSafeZero : (evalCornersAuxC2 (buildCornerParamsC2 inp) 32
      { safeCorners := 0, powerValidCorners := 0, dealValidCorners := 0, spaltungLiableCorners := 0 }).safeCorners = 0 :=
    evalCornersAuxC2_safe_zero_of_all_false _ hCornerSafe0 32 _
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r1 : NormRule :=
    { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  let r7 : NormRule :=
    { ruleId := 7, modality := .forbidden, targetAction := ACT_INTERNAL_DUTY, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  have hR1Strict : triggerStatusCtx ctx r1 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r1
    simp [decide_eq_true hAsOfLe]
  have hR7Strict : triggerStatusCtx ctx r7 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r7
    simp [decide_eq_true hAsOfLe]
  have hR1NoDef : ∀ r2 ∈ rules, defeatsRule r2 r1 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster2DeonticRules at hr2
    dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · unfold triggerStatusCtx; simp [hProk]
    · unfold triggerStatusCtx; simp [h181]
    · unfold triggerStatusCtx; simp [hnoekg]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, opposes]; decide
    · unfold triggerStatusCtx; simp [hBf, EpistemicVal.ofInts]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
  have hR1Out : evalRuleOutcomeCtx ctx rules r1 = .undefeated := by
    unfold evalRuleOutcomeCtx
    rw [hR1Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r1 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r1 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    simp [hSD, hCD]
  have hGet0 : ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered) = .undefeated := by
    unfold evalDeonticQuery; dsimp only
    change ((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 0 .notTriggered = .undefeated
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_0_map_14]
    simp only [hBaseAuth, ↓reduceIte]
    exact hR1Out
  have hR7Mem : r7 ∈ rules := by
    unfold rules buildCluster2DeonticRules; dsimp only
    simp only [List.mem_cons]; right; right; right; right; right; right; left
    dsimp [r7]; rw [hInt]; rfl
  have hR7NoDef : ∀ r2 ∈ rules, defeatsRule r2 r7 = false := by
    intro r2 hr2
    unfold rules buildCluster2DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [defeatsRule, r7, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, ACT_FORM_AND_UMWG, ACT_CLAIM_ENFORCE, opposes]
  have hR7Out : evalRuleOutcomeCtx ctx rules r7 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR7Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r7 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR7NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r7 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR7NoDef r2 hr2]
    simp [hSD, hCD]
  have hIntStrict : (evalDeonticActionCtx ctx rules ACT_INTERNAL_DUTY).strictForbidden = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_true]
    exact ⟨(r7, .undefeated), List.mem_map.mpr ⟨r7, hR7Mem, by simp [hR7Out]⟩, by simp [r7]⟩
  refine ⟨?_, hInt, ?_, ?_, hIntStrict, ?_⟩
  · simp [hBaseAuth, hProk, h181, hEkg, hBf]
  · simp [hBaseAuth, hProk, h181, hEkg, hBf, hInt]
  · change ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered == .undefeated) = true
    rw [hGet0]; rfl
  · simp [hSafeZero]

-- Theorem 2: HGB § 49(2) Prokura Real-Estate Voidness (Unremediable by Clause Rewrite)
theorem prokura_49_2_real_estate_voidness
    (inp : CorporateDealInput)
    (hrk : inp.rep_kind = 2 ∨ inp.rep_kind = 3)
    (hre : inp.is_real_estate_deal = true)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalCorporateDeal2026 inp).prokura_49_2_real_estate_blocked = true ∧
    (evalCorporateDeal2026 inp).external_power_valid = false ∧
    (evalCorporateDeal2026 inp).deal_valid_strict = false ∧
    (evalCorporateDeal2026 inp).deontic_external_power_strict = false ∧
    (synthesizeClauseRewriteC2 inp).found = false := by
  have hProkBool : ∀ (x : CorporateDealInput),
      (x.rep_kind = 2 ∨ x.rep_kind = 3) → x.is_real_estate_deal = true →
      ((normRepKind x.rep_kind == 2 || normRepKind x.rep_kind == 3) && x.is_real_estate_deal) = true := by
    intro x hrx hrex
    rcases hrx with h2 | h3
    · simp [h2, hrex, normRepKind]
    · simp [h3, hrex, normRepKind]
  have hProkInp := hProkBool inp hrk hre
  have hPatchPreserves : ∀ m : Nat,
      (patchInputC2 inp m).rep_kind = inp.rep_kind ∧
      (patchInputC2 inp m).is_real_estate_deal = inp.is_real_estate_deal := by
    intro m
    unfold patchInputC2
    cases Nat.testBit m 0 <;> cases Nat.testBit m 1 <;> cases Nat.testBit m 2 <;>
      cases Nat.testBit m 3 <;> cases Nat.testBit m 4 <;> simp
  have hNoSafeCorner : ∀ m : Nat,
      (evalCornerSummaryOnlyC2 (patchInputC2 inp m)).safeCorners = 0 := by
    intro m
    unfold evalCornerSummaryOnlyC2
    apply evalCornersAuxC2_safe_zero_of_all_false
    intro k
    unfold evalOneCornerC2 buildCornerParamsC2
    have hP := hPatchPreserves m
    have hPr : (patchInputC2 inp m).rep_kind = 2 ∨ (patchInputC2 inp m).rep_kind = 3 := by
      rw [hP.1]; exact hrk
    have hRe : (patchInputC2 inp m).is_real_estate_deal = true := by
      rw [hP.2]; exact hre
    have hPb := hProkBool (patchInputC2 inp m) hPr hRe
    simp [hPb]
  have hSearchNone : ∀ ms best?, (∀ a, best? = some a → False) →
      searchSynthAuxC2 inp ms best? = none := by
    intro ms
    induction ms with
    | nil =>
        intro best? hNone
        unfold searchSynthAuxC2
        cases best? with
        | none => rfl
        | some a => exact False.elim (hNone a rfl)
    | cons hd tl ih =>
        intro best? hNone
        unfold searchSynthAuxC2
        dsimp only
        rw [hNoSafeCorner hd]
        simp only [beq_iff_eq]
        have hNe : ¬ ((0 : Int) = 32) := by omega
        simp only [hNe, ↓reduceIte]
        exact ih best? hNone
  have hSynthFalse : (synthesizeClauseRewriteC2 inp).found = false := by
    unfold synthesizeClauseRewriteC2
    rw [hSearchNone (List.range 32) none (fun _ h => by contradiction)]
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r2 : NormRule :=
    { ruleId := 2, modality := .forbidden, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
      defeats := [1], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  have hR2Mem : r2 ∈ rules := by
    unfold rules buildCluster2DeonticRules; dsimp only
    simp only [List.mem_cons]; right; left
    dsimp [r2]; rw [hProkInp]; rfl
  have hR2Strict : triggerStatusCtx ctx r2 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r2
    simp [decide_eq_true hAsOfLe]
  have hR1NotUndef : ∀ pr1, evalRuleOutcomeCtx ctx rules
      { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
        defeats := [], isContestedBridge := false, premise := pr1, premiseEnvId := 0,
        beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 } ≠ .undefeated := by
    intro pr1 hEq
    let r1Pr : NormRule :=
      { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
        defeats := [], isContestedBridge := false, premise := pr1, premiseEnvId := 0,
        beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
    have hHasSD : hasStrictDefeaterCtx ctx rules r1Pr = true := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_true]
      exact ⟨r2, hR2Mem, by simp [hR2Strict, defeatsRule, r2, r1Pr]⟩
    unfold evalRuleOutcomeCtx at hEq
    by_cases hInact : triggerStatusCtx ctx r1Pr == .inactive
    · simp [hInact] at hEq
    · simp [hInact, hHasSD] at hEq
  have hDeonticFalse : ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered == .undefeated) = false := by
    unfold evalDeonticQuery; dsimp only
    change (((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 0 .notTriggered == .undefeated) = false
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_0_map_14]
    exact beq_false_of_ne (hR1NotUndef _)
  dsimp [evalCorporateDeal2026]
  refine ⟨hProkInp, by simp [hProkInp], by simp [hProkInp], hDeonticFalse, hSynthFalse⟩

-- Theorem 3: BGB § 181 Unexempted Self-Dealing Blocks External Power
theorem bgb_181_unexempted_blocks_power
    (inp : CorporateDealInput)
    (h181 : inp.self_dealing_181_present = true)
    (hnoex : inp.self_dealing_181_exempted = false)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalCorporateDeal2026 inp).bgb_181_blocked = true ∧
    (evalCorporateDeal2026 inp).external_power_valid = false ∧
    (evalCorporateDeal2026 inp).deal_valid_strict = false ∧
    (evalCorporateDeal2026 inp).deontic_external_power_strict = false := by
  have hBlk : (inp.self_dealing_181_present && !inp.self_dealing_181_exempted) = true := by
    simp [h181, hnoex]
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r3 : NormRule :=
    { ruleId := 3, modality := .forbidden, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
      defeats := [1], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  have hR3Mem : r3 ∈ rules := by
    unfold rules buildCluster2DeonticRules; dsimp only
    simp only [List.mem_cons]; right; right; left
    dsimp [r3]; rw [hBlk]; rfl
  have hR3Strict : triggerStatusCtx ctx r3 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r3
    simp [decide_eq_true hAsOfLe]
  have hR1NotUndef : ∀ pr1, evalRuleOutcomeCtx ctx rules
      { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
        defeats := [], isContestedBridge := false, premise := pr1, premiseEnvId := 0,
        beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 } ≠ .undefeated := by
    intro pr1 hEq
    let r1Pr : NormRule :=
      { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
        defeats := [], isContestedBridge := false, premise := pr1, premiseEnvId := 0,
        beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
    have hHasSD : hasStrictDefeaterCtx ctx rules r1Pr = true := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_true]
      exact ⟨r3, hR3Mem, by simp [hR3Strict, defeatsRule, r3, r1Pr]⟩
    unfold evalRuleOutcomeCtx at hEq
    by_cases hInact : triggerStatusCtx ctx r1Pr == .inactive
    · simp [hInact] at hEq
    · simp [hInact, hHasSD] at hEq
  have hDeonticFalse : ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered == .undefeated) = false := by
    unfold evalDeonticQuery; dsimp only
    change (((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 0 .notTriggered == .undefeated) = false
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_0_map_14]
    exact beq_false_of_ne (hR1NotUndef _)
  dsimp [evalCorporateDeal2026]
  refine ⟨hBlk, by simp [hBlk], by simp [hBlk], hDeonticFalse⟩

-- Theorem 4: BGB § 181 Exemption Overrides Self-Dealing Block
theorem bgb_181_exemption_overrides_block
    (inp : CorporateDealInput)
    (hex : inp.self_dealing_181_exempted = true)
    (hrk : inp.rep_kind = 0)
    (hnoekg : inp.einheits_kg_mode = false)
    (hnobf : inp.counterparty_bad_faith_epistemic = 0)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalCorporateDeal2026 inp).bgb_181_blocked = false ∧
    (evalCorporateDeal2026 inp).external_power_valid = true ∧
    (evalCorporateDeal2026 inp).deontic_external_power_strict = true := by
  have hRk : normRepKind inp.rep_kind = 0 := by simp [hrk, normRepKind]
  have hBf : normEp inp.counterparty_bad_faith_epistemic = 0 := by simp [hnobf, normEp]
  have h181 : (inp.self_dealing_181_present && !inp.self_dealing_181_exempted) = false := by
    simp [hex]
  have hBaseAuth : ((normRepKind inp.rep_kind == 0) || (normRepKind inp.rep_kind == 1 && inp.joint_co_signer_present) ||
      (normRepKind inp.rep_kind == 2) || (normRepKind inp.rep_kind == 3 && inp.joint_co_signer_present)) = true := by
    rw [hRk]; rfl
  have hProk : ((normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3) && inp.is_real_estate_deal) = false := by
    rw [hRk]; rfl
  have hEkg : (inp.einheits_kg_mode && inp.kommanditist_voted_approval && decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD)) = false := by
    simp [hnoekg]
  have hEv : (inp.enable_layer_b &&
      (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) &&
      (normEp inp.counterparty_bad_faith_epistemic == 3)) = false := by
    rw [hBf]; simp
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r1 : NormRule :=
    { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  have hR1Strict : triggerStatusCtx ctx r1 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r1
    simp [decide_eq_true hAsOfLe]
  have hR1NoDef : ∀ r2 ∈ rules, defeatsRule r2 r1 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster2DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · unfold triggerStatusCtx; simp [hProk]
    · unfold triggerStatusCtx; simp [h181]
    · unfold triggerStatusCtx; simp [hnoekg]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, opposes]; decide
    · unfold triggerStatusCtx; simp [hBf, EpistemicVal.ofInts]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
  have hR1Out : evalRuleOutcomeCtx ctx rules r1 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR1Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r1 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r1 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    simp [hSD, hCD]
  have hGet0 : ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered) = .undefeated := by
    unfold evalDeonticQuery; dsimp only
    change ((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 0 .notTriggered = .undefeated
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_0_map_14]
    simp only [hBaseAuth, ↓reduceIte]
    exact hR1Out
  dsimp [evalCorporateDeal2026]
  refine ⟨h181, by simp [hBaseAuth, hProk, h181, hEkg, hEv], ?_⟩
  change ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered == .undefeated) = true
  rw [hGet0]; rfl

-- Theorem 5: Pre-MoPeG Bitemporal Epoch (as_of <= 20231231): Einheits-KG Kommanditist Vote Deadlocked & Unremediable
theorem pre_mopeg_einheits_kg_170_deadlock
    (inp : CorporateDealInput)
    (hekg : inp.einheits_kg_mode = true)
    (hvote : inp.kommanditist_voted_approval = true)
    (hpre : max 0 inp.as_of_ymd ≤ 20231231) :
    (evalCorporateDeal2026 inp).pre_mopeg_regime = true ∧
    (evalCorporateDeal2026 inp).einheits_kg_170_blocked = true ∧
    (evalCorporateDeal2026 inp).external_power_valid = false ∧
    (evalCorporateDeal2026 inp).deontic_external_power_strict = false ∧
    (synthesizeClauseRewriteC2 inp).found = false := by
  have hPreBool : decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD) = true := by
    unfold MOPEG_EFFECTIVE_YMD; exact decide_eq_true (by omega)
  have hEkgBlk : (inp.einheits_kg_mode && inp.kommanditist_voted_approval && decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD)) = true := by
    simp [hekg, hvote, hPreBool]
  have hPatchPreserves : ∀ m : Nat,
      (patchInputC2 inp m).einheits_kg_mode = inp.einheits_kg_mode ∧
      (patchInputC2 inp m).kommanditist_voted_approval = inp.kommanditist_voted_approval ∧
      (patchInputC2 inp m).as_of_ymd = inp.as_of_ymd := by
    intro m
    unfold patchInputC2
    cases Nat.testBit m 0 <;> cases Nat.testBit m 1 <;> cases Nat.testBit m 2 <;>
      cases Nat.testBit m 3 <;> cases Nat.testBit m 4 <;> simp
  have hNoSafeCorner : ∀ m : Nat,
      (evalCornerSummaryOnlyC2 (patchInputC2 inp m)).safeCorners = 0 := by
    intro m
    unfold evalCornerSummaryOnlyC2
    apply evalCornersAuxC2_safe_zero_of_all_false
    intro k
    unfold evalOneCornerC2 buildCornerParamsC2
    have hP := hPatchPreserves m
    simp [hP.1, hP.2.1, hP.2.2, hekg, hvote, hPreBool]
  have hSearchNone : ∀ ms best?, (∀ a, best? = some a → False) →
      searchSynthAuxC2 inp ms best? = none := by
    intro ms
    induction ms with
    | nil =>
        intro best? hNone; unfold searchSynthAuxC2
        cases best? with
        | none => rfl
        | some a => exact False.elim (hNone a rfl)
    | cons hd tl ih =>
        intro best? hNone; unfold searchSynthAuxC2
        dsimp only
        rw [hNoSafeCorner hd]
        simp only [beq_iff_eq]
        have hNe : ¬ ((0 : Int) = 32) := by omega
        simp only [hNe, ↓reduceIte]
        exact ih best? hNone
  have hSynthFalse : (synthesizeClauseRewriteC2 inp).found = false := by
    unfold synthesizeClauseRewriteC2
    rw [hSearchNone (List.range 32) none (fun _ h => by contradiction)]
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 20231231 := by dsimp [asOfNat]; omega
  let r4 : NormRule :=
    { ruleId := 4, modality := .forbidden, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
      defeats := [1], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 20231231 }
  have hR4Mem : r4 ∈ rules := by
    unfold rules buildCluster2DeonticRules; dsimp only
    simp only [List.mem_cons]; right; right; right; left
    dsimp [r4]; simp [hekg, hvote]
  have hR4Strict : triggerStatusCtx ctx r4 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r4
    simp [decide_eq_true hAsOfLe]
  have hR1NotUndef : ∀ pr1, evalRuleOutcomeCtx ctx rules
      { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
        defeats := [], isContestedBridge := false, premise := pr1, premiseEnvId := 0,
        beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 } ≠ .undefeated := by
    intro pr1 hEq
    let r1Pr : NormRule :=
      { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
        defeats := [], isContestedBridge := false, premise := pr1, premiseEnvId := 0,
        beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
    have hHasSD : hasStrictDefeaterCtx ctx rules r1Pr = true := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_true]
      exact ⟨r4, hR4Mem, by simp [hR4Strict, defeatsRule, r4, r1Pr]⟩
    unfold evalRuleOutcomeCtx at hEq
    by_cases hInact : triggerStatusCtx ctx r1Pr == .inactive
    · simp [hInact] at hEq
    · simp [hInact, hHasSD] at hEq
  have hDeonticFalse : ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered == .undefeated) = false := by
    unfold evalDeonticQuery; dsimp only
    change (((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 0 .notTriggered == .undefeated) = false
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_0_map_14]
    exact beq_false_of_ne (hR1NotUndef _)
  dsimp [evalCorporateDeal2026]
  refine ⟨hPreBool, hEkgBlk, by simp [hEkgBlk], hDeonticFalse, hSynthFalse⟩

-- Theorem 6: Post-MoPeG Epoch (as_of >= 20240101): HGB § 170(2) n.F. Cures Einheits-KG Organic Vote
theorem post_mopeg_einheits_kg_170_2_cure
    (inp : CorporateDealInput)
    (hekg : inp.einheits_kg_mode = true)
    (hvote : inp.kommanditist_voted_approval = true)
    (hpost : 20240101 ≤ inp.as_of_ymd ∧ inp.as_of_ymd ≤ 99991231)
    (hrk : inp.rep_kind = 0)
    (hno181 : inp.self_dealing_181_present = false)
    (hnobf : inp.counterparty_bad_faith_epistemic = 0) :
    (evalCorporateDeal2026 inp).pre_mopeg_regime = false ∧
    (evalCorporateDeal2026 inp).einheits_kg_170_blocked = false ∧
    (evalCorporateDeal2026 inp).external_power_valid = true ∧
    (evalCorporateDeal2026 inp).deontic_external_power_strict = true := by
  have hPreFalse : decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD) = false := by
    unfold MOPEG_EFFECTIVE_YMD; exact decide_eq_false (by omega)
  have hEkgBlk : (inp.einheits_kg_mode && inp.kommanditist_voted_approval && decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD)) = false := by
    simp [hekg, hvote, hPreFalse]
  have hRk : normRepKind inp.rep_kind = 0 := by simp [hrk, normRepKind]
  have hBf : normEp inp.counterparty_bad_faith_epistemic = 0 := by simp [hnobf, normEp]
  have hBaseAuth : ((normRepKind inp.rep_kind == 0) || (normRepKind inp.rep_kind == 1 && inp.joint_co_signer_present) ||
      (normRepKind inp.rep_kind == 2) || (normRepKind inp.rep_kind == 3 && inp.joint_co_signer_present)) = true := by
    rw [hRk]; rfl
  have hProk : ((normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3) && inp.is_real_estate_deal) = false := by
    rw [hRk]; rfl
  have h181 : (inp.self_dealing_181_present && !inp.self_dealing_181_exempted) = false := by
    simp [hno181]
  have hEv : (inp.enable_layer_b &&
      (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) &&
      (normEp inp.counterparty_bad_faith_epistemic == 3)) = false := by
    rw [hBf]; simp
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r1 : NormRule :=
    { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  have hR1Strict : triggerStatusCtx ctx r1 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r1
    simp [decide_eq_true hAsOfLe]
  have hR1NoDef : ∀ r2 ∈ rules, defeatsRule r2 r1 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster2DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · unfold triggerStatusCtx; simp [hProk]
    · unfold triggerStatusCtx; simp [h181]
    · unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput
      have hNotLe : decide (asOfNat ≤ 20231231) = false := decide_eq_false (by omega)
      simp [hNotLe]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, opposes]; decide
    · unfold triggerStatusCtx; simp [hBf, EpistemicVal.ofInts]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
  have hR1Out : evalRuleOutcomeCtx ctx rules r1 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR1Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r1 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r1 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    simp [hSD, hCD]
  have hGet0 : ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered) = .undefeated := by
    unfold evalDeonticQuery; dsimp only
    change ((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 0 .notTriggered = .undefeated
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_0_map_14]
    simp only [hBaseAuth, ↓reduceIte]
    exact hR1Out
  dsimp [evalCorporateDeal2026]
  refine ⟨hPreFalse, hEkgBlk, by simp [hBaseAuth, hProk, h181, hEkgBlk, hEv], ?_⟩
  change ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered == .undefeated) = true
  rw [hGet0]; rfl

-- Theorem 7: Mandatory Statute (GmbHG § 15(3)/(4) / UmwG) Defeats Layer C Charter Waiver Clause
theorem mandatory_statute_defeats_charter_clause
    (inp : CorporateDealInput)
    (hlayerc : inp.enable_layer_c = true)
    (hcharter : inp.charter_waives_notarial_or_mandatory = true)
    (hdefect : (evalCorporateDeal2026 inp).form_defect_15_3 = true ∨
               (evalCorporateDeal2026 inp).umwg_notarial_failed = true)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalCorporateDeal2026 inp).charter_clause_defeated_by_statute = true ∧
    (evalCorporateDeal2026 inp).deal_valid_strict = false ∧
    (evalCorporateDeal2026 inp).deontic_deal_invalid_strict = true := by
  dsimp [evalCorporateDeal2026] at hdefect ⊢
  have hDefBool : ((inp.share_transfer_deal && !inp.notarial_deed_present) ||
      (decide (normUmwgKind inp.umwg_kind > 0) && !inp.notarial_deed_present)) = true := by
    rcases hdefect with h1 | h2
    · rw [h1]; rfl
    · rw [h2]; simp
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt epMode, asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r9 : NormRule :=
    { ruleId := 9, modality := .forbidden, targetAction := ACT_FORM_AND_UMWG, priorityRank := 2500,
      defeats := [14], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  let r14 : NormRule :=
    { ruleId := 14, modality := .permitted, targetAction := ACT_FORM_AND_UMWG, priorityRank := 500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .respondent, ruleLayer := .layerCContract, validFromYmd := 0, validToYmd := 99991231 }
  have hR9Mem : r9 ∈ rules := by
    unfold rules buildCluster2DeonticRules; dsimp only
    simp only [List.mem_cons]
    right; right; right; right; right; right; right; right; left
    dsimp [r9]; rw [hDefBool]; rfl
  have hR9Strict : triggerStatusCtx ctx r9 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r9
    simp [decide_eq_true hAsOfLe]
  have hR14Strict : triggerStatusCtx ctx r14 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r14
    simp [hlayerc, decide_eq_true hAsOfLe]
  have hR9NoDef : ∀ r2 ∈ rules, defeatsRule r2 r9 = false := by
    intro r2 hr2
    unfold rules buildCluster2DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [defeatsRule, r9, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, ACT_FORM_AND_UMWG, ACT_CLAIM_ENFORCE, opposes]
  have hR9Out : evalRuleOutcomeCtx ctx rules r9 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR9Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r9 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR9NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r9 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp [hR9NoDef r2 hr2]
    simp [hSD, hCD]
  have hR14Out : evalRuleOutcomeCtx ctx rules r14 = .defeated := by
    unfold evalRuleOutcomeCtx; rw [hR14Strict]
    have hNotInact : (TriggerStatus.strict == TriggerStatus.inactive) = false := by decide
    have hHasSD : hasStrictDefeaterCtx ctx rules r14 = true := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_true]
      exact ⟨r9, hR9Mem, by simp [hR9Strict, defeatsRule, r9, r14]⟩
    simp [hNotInact, hHasSD]
  have hGet13 : ((evalDeonticQuery dInp).ruleOutcomes.getD 13 .notTriggered) = .defeated := by
    unfold evalDeonticQuery; dsimp only
    change ((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 13 .notTriggered = .defeated
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_13_map_14]
    have hR14Eq :
        ({ ruleId := 14, modality := .permitted, targetAction := ACT_FORM_AND_UMWG, priorityRank := 500,
           defeats := [], isContestedBridge := false,
           premise := if inp.charter_waives_notarial_or_mandatory then .knownTrue else .knownFalse,
           premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerCContract,
           validFromYmd := 0, validToYmd := 99991231 } : NormRule) = r14 := by
      simp [r14, hcharter]
    change evalRuleOutcomeCtx ctx rules _ = .defeated
    rw [hR14Eq]
    exact hR14Out
  have hDealInv : (evalDeonticActionCtx ctx rules ACT_FORM_AND_UMWG).strictForbidden = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_true]
    exact ⟨(r9, .undefeated), List.mem_map.mpr ⟨r9, hR9Mem, by simp [hR9Out]⟩, by simp [r9]⟩
  refine ⟨?_, ?_, hDealInv⟩
  · change ((evalDeonticQuery dInp).ruleOutcomes.getD 13 .notTriggered == .defeated) = true
    rw [hGet13]; rfl
  · rcases hdefect with h1 | h2
    · simp [h1]
    · simp [h2]

-- Theorem 8: Verjährung BGB § 203 S. 2 3-Month Ablaufhemmung Floor & Extension
theorem verjaehrung_203_s2_ablaufhemmung_floor
    (inp : CorporateDealInput)
    (hact : (evalCorporateDeal2026 inp).ablaufhemmung_203_s2_active = true) :
    let ablaufDate := addMonthsClamped (normDate inp.neg_end_year inp.neg_end_month inp.neg_end_day) BGB_203_S2_ABLAUF_MONTHS
    let actDate := normDate inp.action_year inp.action_month inp.action_day
    (evalCorporateDeal2026 inp).prescription_expiry_ymd = toYmdInt ablaufDate ∧
    (evalCorporateDeal2026 inp).prescription_margin_days = daysOfDate ablaufDate - daysOfDate actDate ∧
    (daysOfDate actDate ≤ daysOfDate ablaufDate → (evalCorporateDeal2026 inp).prescription_time_barred = false) := by
  have hAblauf : (computePrescriptionExpiry inp).2.1 =
      addMonthsClamped (normDate inp.neg_end_year inp.neg_end_month inp.neg_end_day) BGB_203_S2_ABLAUF_MONTHS := by
    dsimp [evalCorporateDeal2026] at hact
    unfold computePrescriptionExpiry at hact ⊢
    dsimp only at hact ⊢
    by_cases hV : (decide (daysOfDate (addDays (computePrescriptionBase inp).2 (max 0 inp.tolling_start_days)) ≤
        daysOfDate (computePrescriptionBase inp).1) &&
        (decide (max 0 inp.tolling_days_negotiation_203 > 0) ||
         decide (max 0 inp.litigation_tolling_days_204 > 0))) = true
    · simp only [hV, ↓reduceIte] at hact ⊢
      by_cases hN : max 0 inp.tolling_days_negotiation_203 > 0
      · simp only [hN, ↓reduceIte] at hact ⊢
        by_cases hAct : daysOfDate (addMonthsClamped (normDate inp.neg_end_year inp.neg_end_month inp.neg_end_day) BGB_203_S2_ABLAUF_MONTHS) >
            daysOfDate (addDays (computePrescriptionBase inp).1 (max 0 inp.tolling_days_negotiation_203 + max 0 inp.litigation_tolling_days_204))
        · simp only [hAct, ↓reduceIte]
        · simp only [decide_eq_false hAct] at hact
          contradiction
      · simp only [hN, ↓reduceIte] at hact
        contradiction
    · simp only [hV, Bool.false_eq_true, ↓reduceIte] at hact
  dsimp [evalCorporateDeal2026]
  rw [hAblauf]
  refine ⟨rfl, rfl, fun hle => ?_⟩
  simp only [decide_eq_false_iff_not]
  omega

-- Theorem 9: UmwG § 14(1) + BGB § 193 Always Shifts to a Non-Weekend Workday with Non-Negative Shift
theorem umwg_14_bgb193_holiday_shift_soundness
    (inp : CorporateDealInput)
    (humwg : 1 ≤ inp.umwg_kind ∧ inp.umwg_kind ≤ 3) :
    let aroseDate := normDate inp.claim_arose_year inp.claim_arose_month inp.claim_arose_day
    let rawDate := addMonthsClamped aroseDate UMWG_14_CHALLENGE_MONTHS
    let hmask := clampInt inp.holiday_mask 0 255
    let shiftedDate := bgb193Shift rawDate .declaration193 hmask
    (evalCorporateDeal2026 inp).umwg_14_raw_deadline_ymd = toYmdInt rawDate ∧
    (evalCorporateDeal2026 inp).umwg_14_shifted_deadline_ymd = toYmdInt shiftedDate ∧
    weekdaySun0 shiftedDate ≠ 0 ∧ weekdaySun0 shiftedDate ≠ 6 ∧
    0 ≤ (evalCorporateDeal2026 inp).umwg_14_bgb193_shift_days := by
  have hUmwgNorm : normUmwgKind inp.umwg_kind = inp.umwg_kind := by
    unfold normUmwgKind
    have h1 : (decide (0 ≤ inp.umwg_kind) && decide (inp.umwg_kind ≤ 3)) = true := by
      simp only [Bool.and_eq_true, decide_eq_true_eq]; omega
    simp [h1]
  have hUmwgGt : normUmwgKind inp.umwg_kind > 0 := by rw [hUmwgNorm]; omega
  have hWd := bgb_193_always_workday
    (addMonthsClamped (normDate inp.claim_arose_year inp.claim_arose_month inp.claim_arose_day) UMWG_14_CHALLENGE_MONTHS)
    (clampInt inp.holiday_mask 0 255)
  have hShiftNonNeg : ∀ d mask,
      0 ≤ daysOfDate (bgb193Shift d .declaration193 mask) - daysOfDate d := by
    intro d mask
    unfold bgb193Shift
    repeat' split
    all_goals first | omega | (rw [daysOfDate_addDays]; omega)
  dsimp [evalCorporateDeal2026]
  simp only [hUmwgGt, ↓reduceIte]
  exact ⟨trivial, trivial, hWd.1, hWd.2, hShiftNonNeg _ _⟩

-- Theorem 10: Rechtsgrundverweisung (§ 125 UmwG) vs Rechtsfolgenverweisung (§ 134(3) UmwG) Distinction
theorem rechtsgrund_vs_rechtsfolgen_verweisung_distinction
    (inp : CorporateDealInput) :
    ((inp.umwg_kind = 2 ∨ inp.umwg_kind = 3) →
      (evalCorporateDeal2026 inp).is_rechtsgrundverweisung_125 = true ∧
      ((evalCorporateDeal2026 inp).umwg_liability_years = 5 ∨
       (evalCorporateDeal2026 inp).umwg_liability_years = 10) ∧
      ((evalCorporateDeal2026 inp).is_rechtsfolgenverweisung_134_3 = true ↔
       inp.anlagegesellschaft_asset_split = true) ∧
      ((evalCorporateDeal2026 inp).anlagegesellschaft_134_triggered = true →
       (evalCorporateDeal2026 inp).is_rechtsfolgenverweisung_134_3 = true)) ∧
    ((inp.umwg_kind ≠ 2 ∧ inp.umwg_kind ≠ 3) →
      (evalCorporateDeal2026 inp).is_rechtsgrundverweisung_125 = false ∧
      (evalCorporateDeal2026 inp).is_rechtsfolgenverweisung_134_3 = false ∧
      (evalCorporateDeal2026 inp).umwg_liability_years = 0 ∧
      (evalCorporateDeal2026 inp).spaltung_liability_exposure_cents = 0) := by
  constructor
  · intro hSp
    have hNorm : normUmwgKind inp.umwg_kind = 2 ∨ normUmwgKind inp.umwg_kind = 3 := by
      unfold normUmwgKind
      rcases hSp with h2 | h3
      · left; simp [h2]
      · right; simp [h3]
    have hRg : ((normUmwgKind inp.umwg_kind == 2) || (normUmwgKind inp.umwg_kind == 3)) = true := by
      rcases hNorm with h | h <;> simp [h]
    dsimp [evalCorporateDeal2026, UMWG_133_PENSION_YEARS, UMWG_133_STANDARD_YEARS]
    refine ⟨hRg, ?_, ?_, ?_⟩
    · rcases hNorm with h | h <;> cases inp.pension_obligation_claim <;> simp [h]
    · simp only [hRg, Bool.true_and]
    · intro hTrig
      simp only [hRg, Bool.true_and, Bool.and_eq_true] at hTrig ⊢
      exact hTrig.1
  · intro hNoSp
    have hNot : normUmwgKind inp.umwg_kind ≠ 2 ∧ normUmwgKind inp.umwg_kind ≠ 3 := by
      unfold normUmwgKind
      by_cases hDom : (0 ≤ inp.umwg_kind && inp.umwg_kind ≤ 3) = true
      · simp [hDom, hNoSp]
      · simp [hDom]
    have hRgF : ((normUmwgKind inp.umwg_kind == 2) || (normUmwgKind inp.umwg_kind == 3)) = false := by
      simp [hNot.1, hNot.2]
    have hNeqT : (normUmwgKind inp.umwg_kind != 2 && normUmwgKind inp.umwg_kind != 3) = true := by
      simp [hNot.1, hNot.2]
    dsimp [evalCorporateDeal2026]
    simp [hRgF, hNeqT]

-- Theorem 11: ZPO Non-Liquet (§ 138 ZPO) Denies Unproven Claimant Evidenz Abuse Claim
theorem zpo_non_liquet_evidenz_burden_soundness
    (inp : CorporateDealInput)
    (hzpo : inp.epistemic_mode = 1)
    (hmiss : inp.counterparty_bad_faith_epistemic = 1)
    (hexceeds : max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents)
    (hnoappr : inp.has_internal_approval = false)
    (hrk : inp.rep_kind = 0)
    (hno181 : inp.self_dealing_181_present = false)
    (hnoekg : inp.einheits_kg_mode = false)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalCorporateDeal2026 inp).missing_evidence_mask = 1 ∧
    (evalCorporateDeal2026 inp).missing_evidence_count = 1 ∧
    (evalCorporateDeal2026 inp).evidenz_abuse_strict = false ∧
    (evalCorporateDeal2026 inp).external_power_valid = true ∧
    (evalCorporateDeal2026 inp).power_valid_corners_count = 32 ∧
    (evalCorporateDeal2026 inp).deontic_external_power_strict = true := by
  have hRk : normRepKind inp.rep_kind = 0 := by simp [hrk, normRepKind]
  have hBf : normEp inp.counterparty_bad_faith_epistemic = 1 := by simp [hmiss, normEp]
  have hEpM : (if inp.epistemic_mode == 1 then (1 : Int) else 0) = 1 := by simp [hzpo]
  have hInt : (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) = true := by
    simp [hexceeds, hnoappr]
  have hBaseAuth : ((normRepKind inp.rep_kind == 0) || (normRepKind inp.rep_kind == 1 && inp.joint_co_signer_present) ||
      (normRepKind inp.rep_kind == 2) || (normRepKind inp.rep_kind == 3 && inp.joint_co_signer_present)) = true := by
    rw [hRk]; rfl
  have hProk : ((normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3) && inp.is_real_estate_deal) = false := by
    rw [hRk]; rfl
  have h181 : (inp.self_dealing_181_present && !inp.self_dealing_181_exempted) = false := by
    simp [hno181]
  have hEkg : (inp.einheits_kg_mode && inp.kommanditist_voted_approval && decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD)) = false := by
    simp [hnoekg]
  have hEv : (inp.enable_layer_b && (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) &&
      (normEp inp.counterparty_bad_faith_epistemic == 3)) = false := by
    rw [hBf]; simp
  have hMissBit : bitNat 0 ((decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) &&
      !inp.has_internal_approval) && (normEp inp.counterparty_bad_faith_epistemic == 1)) = 1 := by
    rw [hInt, hBf]; rfl
  have hAllPV : ∀ m, m < 32 → (evalOneCornerC2 (buildCornerParamsC2 inp) m).powerValid = true := by
    intro m _
    unfold evalOneCornerC2 buildCornerParamsC2
    simp only [hBaseAuth, hProk, h181, hEkg, hBf, hEpM]
    simp
  have hPV32 := evalCornersAuxC2_powerValid_32_of_all_true (buildCornerParamsC2 inp) hAllPV 32
    { safeCorners := 0, powerValidCorners := 0, dealValidCorners := 0, spaltungLiableCorners := 0 } (by omega)
  dsimp only at hPV32
  let rules := buildCluster2DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let dInp : DeonticQueryInput :=
    { rules := rules, doAction := ACT_FORM_AND_UMWG, omitAction := ACT_OMIT_DEAL, contestedDimK := 0,
      epistemicMode := EpistemicMode.ofInt (if inp.epistemic_mode == 1 then 1 else 0), asOfYmd := asOfNat,
      enableLayerB := inp.enable_layer_b, enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hCtxMode : ctx.mode = .nonLiquetZPO := by
    dsimp [ctx, dInp, EvalContext.ofInput]; rw [hEpM]; rfl
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r1 : NormRule :=
    { ruleId := 1, modality := .power, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  have hR1Strict : triggerStatusCtx ctx r1 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r1
    simp [decide_eq_true hAsOfLe]
  have hR1NoDef : ∀ r2 ∈ rules, defeatsRule r2 r1 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster2DeonticRules at hr2; dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · unfold triggerStatusCtx; simp [hProk]
    · unfold triggerStatusCtx; simp [h181]
    · unfold triggerStatusCtx; simp [hnoekg]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, opposes]; decide
    · unfold triggerStatusCtx
      cases hAct6 : isRuleActiveInCtx ctx
          { ruleId := 6, modality := .forbidden, targetAction := ACT_BIND_EXTERNAL, priorityRank := 2500,
            defeats := [1], isContestedBridge := false,
            premise := EpistemicVal.ofInts (if (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) then normEp inp.counterparty_bad_faith_epistemic else 0) 0 0,
            premiseEnvId := 0, beneficiary := .claimant, ruleLayer := .layerBRichterrecht,
            validFromYmd := 0, validToYmd := 99991231 }
      · simp [hAct6]
      · simp [hAct6, hInt, hBf, EpistemicVal.ofInts, BurdenBearer.ofInt, hCtxMode]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_INTERNAL_DUTY, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_CLAIM_ENFORCE, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_BIND_EXTERNAL, ACT_FORM_AND_UMWG, opposes]; decide
  have hR1Out : evalRuleOutcomeCtx ctx rules r1 = .undefeated := by
    unfold evalRuleOutcomeCtx; rw [hR1Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r1 = false := by
      unfold hasStrictDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r1 = false := by
      unfold hasContestedDefeaterCtx; rw [List.any_eq_false]
      intro r2 hr2; simp only [Bool.and_eq_true, beq_iff_eq]; rintro ⟨hS, hD⟩
      rw [hR1NoDef r2 hr2 hD] at hS; contradiction
    simp [hSD, hCD]
  have hGet0 : ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered) = .undefeated := by
    unfold evalDeonticQuery; dsimp only
    change ((buildCluster2DeonticRules inp).map (evalRuleOutcomeCtx ctx rules)).getD 0 .notTriggered = .undefeated
    unfold buildCluster2DeonticRules; dsimp only
    rw [getD_0_map_14]
    simp only [hBaseAuth, ↓reduceIte]
    exact hR1Out
  dsimp [evalCorporateDeal2026]
  refine ⟨by rw [hMissBit]; rfl, by rw [hMissBit]; rfl, hEv,
    by simp [hBaseAuth, hProk, h181, hEkg, hBf], hPV32, ?_⟩
  change ((evalDeonticQuery dInp).ruleOutcomes.getD 0 .notTriggered == .undefeated) = true
  rw [hGet0]; rfl

-- Theorem 12: Universal Safety Across All 32 Corners Implies Full Power, Deal Validity, Zero Spaltung Liability & Timeliness
theorem universally_safe_implies_all_clear
    (inp : CorporateDealInput)
    (h : (evalCorporateDeal2026 inp).universally_safe_all_32_corners = true) :
    (evalCorporateDeal2026 inp).safe_corners_count = 32 ∧
    (evalCorporateDeal2026 inp).power_valid_corners_count = 32 ∧
    (evalCorporateDeal2026 inp).deal_valid_corners_count = 32 ∧
    (evalCorporateDeal2026 inp).spaltung_liable_corners_count = 0 ∧
    (evalCorporateDeal2026 inp).external_power_valid = true ∧
    (evalCorporateDeal2026 inp).internal_duty_forbidden = false ∧
    (evalCorporateDeal2026 inp).deal_valid_strict = true ∧
    (evalCorporateDeal2026 inp).prescription_time_barred = false ∧
    (evalCorporateDeal2026 inp).umwg_14_time_barred = false := by
  dsimp [evalCorporateDeal2026] at h ⊢
  let cParams := buildCornerParamsC2 inp
  let acc0 : CornerSummaryC2 := { safeCorners := 0, powerValidCorners := 0, dealValidCorners := 0, spaltungLiableCorners := 0 }
  have hSafe32 : (evalCornersAuxC2 cParams 32 acc0).safeCorners = 32 := by
    simpa [beq_iff_eq] using h
  have hLePV := evalCornersAuxC2_safe_le_powerValid cParams 32 acc0 (Int.le_refl 0)
  have hLeDV := evalCornersAuxC2_safe_le_dealValid cParams 32 acc0 (Int.le_refl 0)
  have hUb := evalCornersAuxC2_upper_bounds cParams 32 acc0
  have hSpBnd := evalCornersAuxC2_safe_spalt_bounds cParams 32 acc0 (Int.le_refl 0) (Int.le_refl 0)
  have h32 : Int.ofNat 32 = 32 := rfl
  rw [h32] at hUb hSpBnd
  dsimp only [acc0] at hSafe32 hLePV hLeDV hUb hSpBnd
  have hPV32 : (evalCornersAuxC2 cParams 32 acc0).powerValidCorners = 32 := by
    dsimp only [acc0]; omega
  have hDV32 : (evalCornersAuxC2 cParams 32 acc0).dealValidCorners = 32 := by
    dsimp only [acc0]; omega
  have hSp0 : (evalCornersAuxC2 cParams 32 acc0).spaltungLiableCorners = 0 := by
    dsimp only [acc0]; omega
  have hAll := evalCornersAuxC2_safe32_implies_all cParams hSafe32
  have hC0 := hAll 0 (by omega)
  have hC31 := hAll 31 (by omega)
  unfold evalOneCornerC2 at hC0 hC31
  have hb00 : Nat.testBit 0 0 = false := by decide
  have hb01 : Nat.testBit 0 1 = false := by decide
  have hb02 : Nat.testBit 0 2 = false := by decide
  have hb04 : Nat.testBit 0 4 = false := by decide
  have hb31_0 : Nat.testBit 31 0 = true := by decide
  have hb31_1 : Nat.testBit 31 1 = true := by decide
  have hb31_4 : Nat.testBit 31 4 = true := by decide
  rw [hb00, hb01, hb02, hb04] at hC0
  rw [hb31_0, hb31_1, hb31_4] at hC31
  dsimp only [cParams, buildCornerParamsC2] at hC0 hC31
  simp only [Bool.and_eq_true, Bool.or_eq_false_iff, Bool.not_eq_true'] at hC0 hC31
  have hNoInt : ((decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval)) = false :=
    hC0.1.1.2
  have hPrescr : decide (daysOfDate (computePrescriptionExpiry inp).2.1 - daysOfDate (normDate inp.action_year inp.action_month inp.action_day) < 0) = false := by
    have hT0 := hC0.2.1
    rw [if_neg (by simp)] at hT0
    exact hT0
  have hUmwg14 : (decide (normUmwgKind inp.umwg_kind > 0) &&
      decide (daysOfDate (bgb193Shift (addMonthsClamped (normDate inp.claim_arose_year inp.claim_arose_month inp.claim_arose_day) UMWG_14_CHALLENGE_MONTHS)
        .declaration193 (clampInt inp.holiday_mask 0 255)) -
        daysOfDate (normDate inp.action_year inp.action_month inp.action_day) < 0)) = false := by
    have hT31 := hC31.2.2
    simp only [↓reduceIte] at hT31
    exact hT31
  have hPower : ((normRepKind inp.rep_kind == 0 || normRepKind inp.rep_kind == 1 && inp.joint_co_signer_present ||
        normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3 && inp.joint_co_signer_present) &&
      !((normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3) && inp.is_real_estate_deal) &&
      !(inp.self_dealing_181_present && !inp.self_dealing_181_exempted) &&
      !(inp.einheits_kg_mode && inp.kommanditist_voted_approval && decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD)) &&
      !(inp.enable_layer_b && (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) &&
        normEp inp.counterparty_bad_faith_epistemic == 3)) = true := by
    have hP31 := hC31.1.1.1.1
    simp only [hNoInt, Bool.and_false, Bool.false_and, Bool.not_false, Bool.and_true] at hP31 ⊢
    simp only [Bool.and_eq_true, Bool.not_eq_true']
    exact hP31.1
  have hDeal : ((normRepKind inp.rep_kind == 0 || normRepKind inp.rep_kind == 1 && inp.joint_co_signer_present ||
        normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3 && inp.joint_co_signer_present) &&
      !((normRepKind inp.rep_kind == 2 || normRepKind inp.rep_kind == 3) && inp.is_real_estate_deal) &&
      !(inp.self_dealing_181_present && !inp.self_dealing_181_exempted) &&
      !(inp.einheits_kg_mode && inp.kommanditist_voted_approval && decide (max 0 inp.as_of_ymd < MOPEG_EFFECTIVE_YMD)) &&
      !(inp.enable_layer_b && (decide (max 0 inp.transaction_value_cents > max 0 inp.approval_threshold_cents) && !inp.has_internal_approval) &&
        normEp inp.counterparty_bad_faith_epistemic == 3) &&
      !(inp.share_transfer_deal && !inp.notarial_deed_present) &&
      !((inp.share_transfer_deal || decide (normUmwgKind inp.umwg_kind > 0)) && inp.informal_earnout_side_letter) &&
      !(decide (normUmwgKind inp.umwg_kind > 0) && !inp.notarial_deed_present) &&
      !(decide (normUmwgKind inp.umwg_kind > 0) &&
        decide ((if max 0 (10000 - clampInt inp.conflicted_shares_bps 0 10000) == 0 then 0
          else (max 0 (clampInt inp.vote_yes_bps 0 10000 - clampInt inp.conflicted_shares_bps 0 10000) * 10000).ediv
            (max 0 (10000 - clampInt inp.conflicted_shares_bps 0 10000))) < UMWG_SUPERMAJORITY_BPS)) &&
      !(decide (normUmwgKind inp.umwg_kind > 0) && inp.sonderrechte_impaired && !inp.sonderrechte_consented)) = true := by
    have hD31 := hC31.1.1.1
    have hForm31 := hD31.2
    have hSide : ((inp.share_transfer_deal || decide (normUmwgKind inp.umwg_kind > 0)) && inp.informal_earnout_side_letter) = false := by
      cases hSL : ((inp.share_transfer_deal || decide (normUmwgKind inp.umwg_kind > 0)) && inp.informal_earnout_side_letter)
      · rfl
      · simp only [hSL, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at hForm31
        split at hForm31 <;> simp at hForm31
    simp only [hPower, hSide, Bool.true_and, Bool.not_false]
    simp only [hSide, Bool.not_true, Bool.false_eq_true, ↓reduceIte, Bool.or_false] at hForm31
    rcases hForm31 with ⟨⟨⟨⟨hF1, hF2⟩, hF3⟩, hF4⟩, _⟩
    simp only [hF1, hF2, hF3, hF4, Bool.not_false, Bool.and_true]
  refine ⟨hSafe32, hPV32, hDV32, hSp0, hPower, hNoInt, hDeal, hPrescr, ?_⟩
  · cases hU : decide (normUmwgKind inp.umwg_kind > 0)
    · simp [hU]
    · have hU1 : normUmwgKind inp.umwg_kind > 0 := by simpa using hU
      simp only [hU, Bool.true_and] at hUmwg14
      simp [hU1, hUmwg14]

-- Theorem 13: Clause Rewrite Synthesizer Soundness, Completeness, and Cost/Popcount Optimality
private def ValidSynthCandC2 (inp : CorporateDealInput) (c : SynthCandC2) : Prop :=
  c.summary = evalCornerSummaryOnlyC2 (patchInputC2 inp c.mask) ∧
  c.summary.safeCorners = 32 ∧
  c.cost = maskCostCentsC2 c.mask ∧
  c.pop = popcount5 c.mask

private theorem searchSynthAuxC2_preserves_valid
    (inp : CorporateDealInput) (ms : List Nat) (best? : Option SynthCandC2)
    (hInv : ∀ a, best? = some a → ValidSynthCandC2 inp a) :
    ∀ b, searchSynthAuxC2 inp ms best? = some b →
      ValidSynthCandC2 inp b ∧
      (∀ a, best? = some a → b.cost < a.cost ∨ (b.cost = a.cost ∧ b.pop ≤ a.pop)) := by
  induction ms generalizing best? with
  | nil =>
      intro b hb
      unfold searchSynthAuxC2 at hb
      refine ⟨hInv b hb, ?_⟩
      intro a ha
      rw [ha] at hb
      injection hb with hEq
      rw [hEq]
      exact Or.inr ⟨rfl, Int.le_refl _⟩
  | cons m ms ih =>
      intro b hb
      unfold searchSynthAuxC2 at hb
      dsimp only at hb
      by_cases hSafe : (evalCornerSummaryOnlyC2 (patchInputC2 inp m)).safeCorners == 32
      · simp only [hSafe, ↓reduceIte] at hb
        let cand : SynthCandC2 :=
          { mask := m, cost := maskCostCentsC2 m, pop := popcount5 m, summary := evalCornerSummaryOnlyC2 (patchInputC2 inp m) }
        have hCandValid : ValidSynthCandC2 inp cand :=
          ⟨rfl, by simpa [beq_iff_eq] using hSafe, rfl, rfl⟩
        cases hBest : best? with
        | none =>
            rw [hBest] at hb
            dsimp only at hb
            have hRec := ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
            exact ⟨hRec.1, fun a ha => by contradiction⟩
        | some cur =>
            rw [hBest] at hb
            dsimp only at hb
            have hCurValid := hInv cur hBest
            by_cases hBet : betterSynthCandC2 cand cur = true
            · simp only [hBet, ↓reduceIte] at hb
              have hRec := ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
              refine ⟨hRec.1, fun a ha => ?_⟩
              injection ha with hEq
              rw [← hEq]
              have hRel := hRec.2 cand rfl
              unfold betterSynthCandC2 at hBet
              simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hBet
              dsimp only [cand] at hRel hBet
              rcases hRel with hLt | ⟨hEqCost, hPopLe⟩
              · rcases hBet with hCLt | ⟨hCEq, _⟩
                · left; omega
                · left; omega
              · rcases hBet with hCLt | ⟨hCEq, hPLt | ⟨hPEq, _⟩⟩
                · left; omega
                · right; exact ⟨by omega, by omega⟩
                · right; exact ⟨by omega, by omega⟩
            · simp only [hBet, Bool.false_eq_true, ↓reduceIte] at hb
              have hRec := ih (some cur) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) b hb
              refine ⟨hRec.1, fun a ha => ?_⟩
              injection ha with hEq
              rw [← hEq]
              exact hRec.2 cur rfl
      · simp only [hSafe, Bool.false_eq_true, ↓reduceIte] at hb
        exact ih best? hInv b hb

private theorem searchSynthAuxC2_non_none (inp : CorporateDealInput) (ms : List Nat) (c : SynthCandC2) :
    ∃ b, searchSynthAuxC2 inp ms (some c) = some b := by
  induction ms generalizing c with
  | nil => exact ⟨c, rfl⟩
  | cons x xs ih =>
      unfold searchSynthAuxC2
      dsimp only
      by_cases h2 : (evalCornerSummaryOnlyC2 (patchInputC2 inp x)).safeCorners == 32
      · simp only [h2, ↓reduceIte]
        by_cases h3 : betterSynthCandC2
            { mask := x, cost := maskCostCentsC2 x, pop := popcount5 x, summary := evalCornerSummaryOnlyC2 (patchInputC2 inp x) } c = true
        · simp only [h3, ↓reduceIte]; exact ih _
        · simp only [h3, Bool.false_eq_true, ↓reduceIte]; exact ih _
      · simp only [h2, Bool.false_eq_true, ↓reduceIte]; exact ih _

private theorem searchSynthAuxC2_finds_optimal
    (inp : CorporateDealInput) (ms : List Nat) (best? : Option SynthCandC2)
    (hInv : ∀ a, best? = some a → ValidSynthCandC2 inp a) :
    ∀ m ∈ ms,
      (evalCornerSummaryOnlyC2 (patchInputC2 inp m)).safeCorners = 32 →
      ∃ b, searchSynthAuxC2 inp ms best? = some b ∧
        (b.cost < maskCostCentsC2 m ∨ (b.cost = maskCostCentsC2 m ∧ b.pop ≤ popcount5 m)) := by
  induction ms generalizing best? with
  | nil => intro m hm; cases hm
  | cons hd tl ih =>
      intro m hm hSafe
      unfold searchSynthAuxC2
      dsimp only
      rcases List.mem_cons.mp hm with rfl | hmTl
      · have hSafeEq : ((evalCornerSummaryOnlyC2 (patchInputC2 inp m)).safeCorners == 32) = true :=
          beq_iff_eq.mpr hSafe
        simp only [hSafeEq, ↓reduceIte]
        let cand : SynthCandC2 :=
          { mask := m, cost := maskCostCentsC2 m, pop := popcount5 m, summary := evalCornerSummaryOnlyC2 (patchInputC2 inp m) }
        have hCandValid : ValidSynthCandC2 inp cand := ⟨rfl, hSafe, rfl, rfl⟩
        cases hBest : best? with
        | none =>
            dsimp only
            rcases searchSynthAuxC2_non_none inp tl cand with ⟨b, hb⟩
            have hPres := searchSynthAuxC2_preserves_valid inp tl (some cand)
              (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
            exact ⟨b, hb, hPres.2 cand rfl⟩
        | some cur =>
            dsimp only
            have hCurValid := hInv cur hBest
            by_cases hBet : betterSynthCandC2 cand cur = true
            · simp only [hBet, ↓reduceIte]
              rcases searchSynthAuxC2_non_none inp tl cand with ⟨b, hb⟩
              have hPres := searchSynthAuxC2_preserves_valid inp tl (some cand)
                (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
              exact ⟨b, hb, hPres.2 cand rfl⟩
            · simp only [hBet, Bool.false_eq_true, ↓reduceIte]
              rcases searchSynthAuxC2_non_none inp tl cur with ⟨b, hb⟩
              have hPres := searchSynthAuxC2_preserves_valid inp tl (some cur)
                (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) b hb
              have hBetF : betterSynthCandC2 cand cur = false := Bool.eq_false_iff.mpr hBet
              unfold betterSynthCandC2 at hBetF
              simp only [Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not,
                beq_eq_false_iff_ne] at hBetF
              have hSub := hPres.2 cur rfl
              refine ⟨b, hb, ?_⟩
              rcases hSub with hBLt | ⟨hBEq, hBPop⟩
              · left; omega
              · by_cases hCEq : cur.cost = maskCostCentsC2 m
                · right; refine ⟨by omega, ?_⟩
                  rcases hBetF.2 with hNe | hNPop
                  · exact absurd hCEq.symm hNe
                  · omega
                · left; omega
      · by_cases hHdSafe : (evalCornerSummaryOnlyC2 (patchInputC2 inp hd)).safeCorners == 32
        · simp only [hHdSafe, ↓reduceIte]
          let cand : SynthCandC2 :=
            { mask := hd, cost := maskCostCentsC2 hd, pop := popcount5 hd, summary := evalCornerSummaryOnlyC2 (patchInputC2 inp hd) }
          have hCandValid : ValidSynthCandC2 inp cand :=
            ⟨rfl, by simpa [beq_iff_eq] using hHdSafe, rfl, rfl⟩
          cases hBest : best? with
          | none =>
              exact ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) m hmTl hSafe
          | some cur =>
              have hCurValid := hInv cur hBest
              by_cases hBet : betterSynthCandC2 cand cur = true
              · simp only [hBet, ↓reduceIte]
                exact ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) m hmTl hSafe
              · simp only [hBet, Bool.false_eq_true, ↓reduceIte]
                exact ih (some cur) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) m hmTl hSafe
        · simp only [hHdSafe, Bool.false_eq_true, ↓reduceIte]
          exact ih best? hInv m hmTl hSafe

theorem clause_rewrite_soundness (inp : CorporateDealInput) :
    let syn := synthesizeClauseRewriteC2 inp
    (syn.found = true →
      (evalCorporateDeal2026 (patchInputC2 inp (Int.toNat syn.action_mask))).universally_safe_all_32_corners = true ∧
      syn.universally_safe_after = true ∧
      syn.safe_corners_after = 32 ∧
      syn.invalid_or_liable_corners_after = 0 ∧
      ∀ m : Nat, m < 32 →
        (evalCorporateDeal2026 (patchInputC2 inp m)).universally_safe_all_32_corners = true →
        syn.total_cost_cents ≤ maskCostCentsC2 m ∧
        (syn.total_cost_cents = maskCostCentsC2 m → popcount5 (Int.toNat syn.action_mask) ≤ popcount5 m)) ∧
    (syn.found = false →
      ∀ m : Nat, m < 32 →
        (evalCorporateDeal2026 (patchInputC2 inp m)).universally_safe_all_32_corners = false) := by
  dsimp only [synthesizeClauseRewriteC2]
  cases hSearch : searchSynthAuxC2 inp (List.range 32) none with
  | none =>
      dsimp only
      refine ⟨fun h => by contradiction, fun _ m hm => ?_⟩
      by_cases hSafe : (evalCorporateDeal2026 (patchInputC2 inp m)).universally_safe_all_32_corners = true
      · exfalso
        have hSum32 : (evalCornerSummaryOnlyC2 (patchInputC2 inp m)).safeCorners = 32 := by
          simpa [evalCorporateDeal2026, evalCornerSummaryOnlyC2, beq_iff_eq] using hSafe
        have hOpt := searchSynthAuxC2_finds_optimal inp (List.range 32) none (fun _ h => by contradiction)
          m (List.mem_range.mpr hm) hSum32
        rcases hOpt with ⟨b, hb, _⟩
        rw [hSearch] at hb
        contradiction
      · exact Bool.eq_false_iff.mpr hSafe
  | some best =>
      dsimp only
      have hValid := (searchSynthAuxC2_preserves_valid inp (List.range 32) none
        (fun _ h => by contradiction) best hSearch).1
      rcases hValid with ⟨hSumEq, hSafe32, hCostEq, hPopEq⟩
      have hPatchedUniv :
          (evalCorporateDeal2026 (patchInputC2 inp best.mask)).universally_safe_all_32_corners = true := by
        change ((evalCornerSummaryOnlyC2 (patchInputC2 inp best.mask)).safeCorners == 32) = true
        rw [← hSumEq, hSafe32]
        rfl
      refine ⟨fun _ => ?_, fun h => by contradiction⟩
      refine ⟨?_, ?_, hSafe32, by simp [hSafe32], ?_⟩
      · simpa [Int.toNat_ofNat] using hPatchedUniv
      · simp [hSafe32]
      · intro m hm hMSafe
        have hMSum32 : (evalCornerSummaryOnlyC2 (patchInputC2 inp m)).safeCorners = 32 := by
          simpa [evalCorporateDeal2026, evalCornerSummaryOnlyC2, beq_iff_eq] using hMSafe
        have hOpt := searchSynthAuxC2_finds_optimal inp (List.range 32) none (fun _ h => by contradiction)
          m (List.mem_range.mpr hm) hMSum32
        rcases hOpt with ⟨b, hb, hRel⟩
        rw [hSearch] at hb
        injection hb with hEq
        rw [← hEq] at hRel
        have hToNat : Int.toNat (Int.ofNat best.mask) = best.mask := Int.toNat_ofNat best.mask
        rw [hToNat, ← hPopEq]
        rcases hRel with hLt | ⟨hCEq, hPLe⟩
        · exact ⟨by omega, fun hEqC => by omega⟩
        · exact ⟨by omega, fun _ => hPLe⟩

-- =========================================================================
-- Nicht-Leerheit Witness: Joint Satisfiability of All Theorem Preconditions
-- =========================================================================

private def witnessBaseInputC2 : CorporateDealInput :=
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

private theorem witness_charter_form_defect :
    (evalCorporateDeal2026 { witnessBaseInputC2 with notarial_deed_present := false, charter_waives_notarial_or_mandatory := true }).form_defect_15_3 = true := by
  decide

private theorem witness_ablauf_active :
    (evalCorporateDeal2026 { witnessBaseInputC2 with
      claim_arose_year := 2022, claim_arose_month := 5, claim_arose_day := 10,
      knowledge_year := 2023, knowledge_month := 2, knowledge_day := 15,
      tolling_start_days := 1000, tolling_days_negotiation_203 := 10,
      neg_end_year := 2026, neg_end_month := 10, neg_end_day := 15,
      action_year := 2027, action_month := 1, action_day := 15 }).ablaufhemmung_203_s2_active = true := by
  decide

private theorem witness_univ_safe :
    (evalCorporateDeal2026 witnessBaseInputC2).universally_safe_all_32_corners = true := by
  decide

theorem nicht_leerheit_cluster2_preconditions :
    ∃ (inpTrap inpProk inp181Blk inp181Ex inpPreMopeg inpPostMopeg inpCharter inpAblauf inpUmwg inpZpo inpUniv : CorporateDealInput),
      -- Theorem 1 (Valid-Yet-Forbidden Trap)
      (inpTrap.rep_kind = 0 ∧ inpTrap.self_dealing_181_present = false ∧
       inpTrap.einheits_kg_mode = false ∧ inpTrap.counterparty_bad_faith_epistemic = 0 ∧
       max 0 inpTrap.transaction_value_cents > max 0 inpTrap.approval_threshold_cents ∧
       inpTrap.has_internal_approval = false ∧ inpTrap.as_of_ymd ≤ 99991231) ∧
      -- Theorem 2 (HGB § 49(2) Prokura Real Estate)
      ((inpProk.rep_kind = 2 ∨ inpProk.rep_kind = 3) ∧
       inpProk.is_real_estate_deal = true ∧ inpProk.as_of_ymd ≤ 99991231) ∧
      -- Theorem 3 (BGB § 181 Unexempted)
      (inp181Blk.self_dealing_181_present = true ∧
       inp181Blk.self_dealing_181_exempted = false ∧ inp181Blk.as_of_ymd ≤ 99991231) ∧
      -- Theorem 4 (BGB § 181 Exempted Override)
      (inp181Ex.self_dealing_181_exempted = true ∧ inp181Ex.rep_kind = 0 ∧
       inp181Ex.einheits_kg_mode = false ∧ inp181Ex.counterparty_bad_faith_epistemic = 0 ∧
       inp181Ex.as_of_ymd ≤ 99991231) ∧
      -- Theorem 5 (Pre-MoPeG Einheits-KG Deadlock)
      (inpPreMopeg.einheits_kg_mode = true ∧ inpPreMopeg.kommanditist_voted_approval = true ∧
       max 0 inpPreMopeg.as_of_ymd ≤ 20231231) ∧
      -- Theorem 6 (Post-MoPeG Einheits-KG Cure)
      (inpPostMopeg.einheits_kg_mode = true ∧ inpPostMopeg.kommanditist_voted_approval = true ∧
       20240101 ≤ inpPostMopeg.as_of_ymd ∧ inpPostMopeg.as_of_ymd ≤ 99991231 ∧
       inpPostMopeg.rep_kind = 0 ∧ inpPostMopeg.self_dealing_181_present = false ∧
       inpPostMopeg.counterparty_bad_faith_epistemic = 0) ∧
      -- Theorem 7 (Mandatory Statute Defeats Layer C Charter)
      (inpCharter.enable_layer_c = true ∧ inpCharter.charter_waives_notarial_or_mandatory = true ∧
       ((evalCorporateDeal2026 inpCharter).form_defect_15_3 = true ∨
        (evalCorporateDeal2026 inpCharter).umwg_notarial_failed = true) ∧
       inpCharter.as_of_ymd ≤ 99991231) ∧
      -- Theorem 8 (Verjährung § 203 S. 2 Ablaufhemmung)
      ((evalCorporateDeal2026 inpAblauf).ablaufhemmung_203_s2_active = true) ∧
      -- Theorem 9 & 10 (UmwG § 14 + Rechtsgrund vs Rechtsfolgen)
      (1 ≤ inpUmwg.umwg_kind ∧ inpUmwg.umwg_kind ≤ 3 ∧
       (inpUmwg.umwg_kind = 2 ∨ inpUmwg.umwg_kind = 3)) ∧
      -- Theorem 11 (ZPO Non-Liquet)
      (inpZpo.epistemic_mode = 1 ∧ inpZpo.counterparty_bad_faith_epistemic = 1 ∧
       max 0 inpZpo.transaction_value_cents > max 0 inpZpo.approval_threshold_cents ∧
       inpZpo.has_internal_approval = false ∧ inpZpo.rep_kind = 0 ∧
       inpZpo.self_dealing_181_present = false ∧ inpZpo.einheits_kg_mode = false ∧
       inpZpo.as_of_ymd ≤ 99991231) ∧
      -- Theorem 12 (Universal Safety)
      ((evalCorporateDeal2026 inpUniv).universally_safe_all_32_corners = true) := by
  refine ⟨
    { witnessBaseInputC2 with transaction_value_cents := 50000000, has_internal_approval := false },
    { witnessBaseInputC2 with rep_kind := 2, is_real_estate_deal := true, share_transfer_deal := false },
    { witnessBaseInputC2 with self_dealing_181_present := true, self_dealing_181_exempted := false },
    { witnessBaseInputC2 with self_dealing_181_present := true, self_dealing_181_exempted := true },
    { witnessBaseInputC2 with einheits_kg_mode := true, kommanditist_voted_approval := true, as_of_ymd := 20231215 },
    { witnessBaseInputC2 with einheits_kg_mode := true, kommanditist_voted_approval := true, as_of_ymd := 20261209 },
    { witnessBaseInputC2 with notarial_deed_present := false, charter_waives_notarial_or_mandatory := true },
    { witnessBaseInputC2 with
      claim_arose_year := 2022, claim_arose_month := 5, claim_arose_day := 10,
      knowledge_year := 2023, knowledge_month := 2, knowledge_day := 15,
      tolling_start_days := 1000, tolling_days_negotiation_203 := 10,
      neg_end_year := 2026, neg_end_month := 10, neg_end_day := 15,
      action_year := 2027, action_month := 1, action_day := 15 },
    { witnessBaseInputC2 with
      share_transfer_deal := false, umwg_kind := 2, vote_yes_bps := 8500,
      anlagegesellschaft_asset_split := true, operates_business_only_transferor := true,
      spaltung_operating_unit_cents := 100000000 },
    { witnessBaseInputC2 with
      transaction_value_cents := 50000000, has_internal_approval := false,
      counterparty_bad_faith_epistemic := 1, epistemic_mode := 1 },
    witnessBaseInputC2,
    ?_⟩
  refine ⟨by decide, by decide, by decide, by decide, by decide, by decide, ?_, witness_ablauf_active, by decide, by decide, witness_univ_safe⟩
  exact ⟨rfl, rfl, Or.inl witness_charter_form_defect, by decide⟩

end NormVM.CorporateDeal2026
