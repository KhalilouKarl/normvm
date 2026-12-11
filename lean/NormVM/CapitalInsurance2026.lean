-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DeonticCore
import NormVM.HortyPrecedent
import NormVM.BgbDeadlines

namespace NormVM.CapitalInsurance2026

open NormVM.DeonticCore
open NormVM.HortyPrecedent
open NormVM.BgbDeadlines

/-!
# Cluster #4 (Wave 2) — EU Capital Requirements & German Financial / Insurance Supervision
Mechanizes five instruments strictly on `NormVM.DeonticCore`, `NormVM.HortyPrecedent`,
and `NormVM.BgbDeadlines` using exact signed fixed-point integers (`Int`, basis points, cents):
  1. `eu_crr3`: Regulation (EU) 2024/1623 (CRR III) — Pillar 1 ratios, 2025–2030+ output-floor
     phase-in (50% -> 72.5%), Art. 395 large-exposure 25% / 15% G-SII caps, Art. 501 SME
     supporting factor (0.7619 / 0.85 exact scaled rational), and Level 0 EU primacy
     (`priorityRank 3500`) over national `KWG` waivers (`priorityRank 2500`).
  2. `wphg`: Wertpapierhandelsgesetz (§§ 33, 40, 44, 63, 64, 80, 120) — 9 shareholding
     thresholds (3%..75%), 4-day notice & 3-day issuer publication, § 44 voting-rights
     suspension + 6-month extension + <10% minor-deviation safe harbor + dividend carve-out,
     MiFID II suitability/product governance/DORA ICT, and § 120 Abs. 18 fine ceiling.
  3. `kagb`: Kapitalanlagegesetzbuch (§§ 1, 2, 20, 44, 214, 285) — OGAW/AIFM classification,
     EUR 100M leveraged vs EUR 500M unleveraged 5-year lock-up thresholds, § 20 full license
     vs § 44 registration-only regime, § 214 risk diversification, and § 285 fair-value gate.
  4. `vag_2016`: Versicherungsaufsichtsgesetz (§§ 89, 122, 134, 135) — Solvency II SCR
     (basic + approved ancillary own funds) vs MCR (basic own funds only), 4-stage supervisory
     ladder, and 1-month / 2-month `BgbDeadlines` plan submission dates.
  5. `vvg_2008`: Versicherungsvertragsgesetz (§§ 19, 21, 28, 37, 38, 81) — pre-contractual
     disclosure remedies, fault-tier proportionality (excluding open-ended judicial weighing
     under `TIER_3_NON_FORMALIZABLE_BY_DESIGN` via explicit cut bps + pinned BGH IV ZR
     `HortyPrecedent` factors), causality escapes, and §§ 37–38 premium-default deadlines
     with 16-state `BgbDeadlines` holiday integration.

Zero proof holes, zero floating-point arithmetic, zero unverified evaluation escapes,
and zero custom declarations.
-/

-- =========================================================================
-- Shared Exact Fixed-Point Helpers
-- =========================================================================

def clampNonNeg (x : Int) : Int :=
  if x < 0 then 0 else x

def clampBps (x : Int) : Int :=
  if x < 0 then 0 else if x > 10000 then 10000 else x

def nonnegDiv (num den : Int) : Int :=
  if num <= 0 || den <= 0 then 0 else Int.ediv num den

def absDiffInt (a b : Int) : Int :=
  if a >= b then a - b else b - a

def dateToYmd (d : DateYMD) : Int :=
  d.year * 10000 + d.month * 100 + d.day

-- =========================================================================
-- Statutory Constants
-- =========================================================================

def RANK_EU_CRR3 : Nat := 3500
def RANK_KWG_BUND : Nat := 2500

def CRR3_CET1_MIN_BPS : Int := 450
def CRR3_TIER1_MIN_BPS : Int := 600
def CRR3_TOTAL_CAP_MIN_BPS : Int := 800
def CRR3_CONSERVATION_BUFFER_BPS : Int := 250
def CRR3_SME_THRESHOLD_CENTS : Int := 250000000
def CRR3_SME_FACTOR_LOW_BPS : Int := 7619
def CRR3_SME_FACTOR_HIGH_BPS : Int := 8500
def CRR3_LARGE_EXP_CAP_BPS : Int := 2500
def CRR3_GSII_LARGE_EXP_CAP_BPS : Int := 1500

def WPHG_120_MIN_CORP_FINE_CENTS : Int := 1000000000

def KAGB_LEVERAGED_THRESHOLD_CENTS : Int := 10000000000
def KAGB_UNLEVERAGED_5Y_THRESHOLD_CENTS : Int := 50000000000

-- =========================================================================
-- 1. EU CRR III (Regulation (EU) 2024/1623) x KWG Primacy
-- =========================================================================

/-- Art. 92(3) & Art. 465(1) CRR III output-floor phase-in schedule in basis points. -/
def crr3OutputFloorBps (reportingYear : Int) : Int :=
  (if reportingYear >= 2025 then 5000 else 0) +
  (if reportingYear >= 2026 then 500 else 0) +
  (if reportingYear >= 2027 then 500 else 0) +
  (if reportingYear >= 2028 then 500 else 0) +
  (if reportingYear >= 2029 then 500 else 0) +
  (if reportingYear >= 2030 then 250 else 0)

structure Crr3Input where
  reporting_year : Int
  cet1_cents : Int
  at1_cents : Int
  tier2_cents : Int
  modelled_rwa_non_sme_cents : Int
  standardized_rwa_non_sme_cents : Int
  sme_qualifying_exposure_cents : Int
  sme_risk_weight_bps : Int
  sme_eligible_art501 : Bool
  extra_buffer_bps : Int
  max_single_exposure_cents : Int
  is_gsii_to_gsii_exposure : Bool
  kwg_national_waiver_claimed : Bool
  epistemic_mode : Int
  deriving BEq

structure Crr3Output where
  output_floor_bps : Int
  sme_adj_rwa_cents : Int
  sme_rwa_relief_cents : Int
  floor_trea_cents : Int
  effective_trea_cents : Int
  output_floor_binding : Bool
  cet1_ratio_bps : Int
  tier1_ratio_bps : Int
  total_cap_ratio_bps : Int
  pillar1_compliant : Bool
  mda_restriction_triggered : Bool
  large_exposure_breach : Bool
  eu_primacy_preempted_kwg : Bool
  deontic_strict_forbidden : Bool
  deriving Repr, DecidableEq, BEq

def crr3DeonticRules (crr3Breached kwgWaiverClaimed : Bool) : List NormRule :=
  [ { ruleId := 401
      modality := .forbidden
      targetAction := 0
      priorityRank := RANK_EU_CRR3
      defeats := []
      isContestedBridge := false
      premise := if crr3Breached then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 20250101
      validToYmd := 99991231 }
  , { ruleId := 402
      modality := .permitted
      targetAction := 0
      priorityRank := RANK_KWG_BUND
      defeats := []
      isContestedBridge := false
      premise := if kwgWaiverClaimed then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 19610710
      validToYmd := 99991231 } ]

def evalCrr3 (inp : Crr3Input) : Crr3Output :=
  let cet1 := clampNonNeg inp.cet1_cents
  let at1 := clampNonNeg inp.at1_cents
  let t2 := clampNonNeg inp.tier2_cents
  let tier1 := cet1 + at1
  let totalCap := tier1 + t2
  let smeExp := clampNonNeg inp.sme_qualifying_exposure_cents
  let smeRw := clampNonNeg inp.sme_risk_weight_bps
  let smeT1 := min smeExp CRR3_SME_THRESHOLD_CENTS
  let smeT2 := max 0 (smeExp - CRR3_SME_THRESHOLD_CENTS)
  let smeRawT1 := nonnegDiv (smeT1 * smeRw) 10000
  let smeRawT2 := nonnegDiv (smeT2 * smeRw) 10000
  let smeRawRwa := smeRawT1 + smeRawT2
  let smeAdjRwa :=
    if inp.sme_eligible_art501 then
      nonnegDiv (smeRawT1 * CRR3_SME_FACTOR_LOW_BPS) 10000 +
      nonnegDiv (smeRawT2 * CRR3_SME_FACTOR_HIGH_BPS) 10000
    else
      smeRawRwa
  let smeRelief := smeRawRwa - smeAdjRwa
  let modRwa := clampNonNeg inp.modelled_rwa_non_sme_cents + smeAdjRwa
  let stdRwa := clampNonNeg inp.standardized_rwa_non_sme_cents + smeAdjRwa
  let floorBps := crr3OutputFloorBps inp.reporting_year
  let floorTrea := nonnegDiv (stdRwa * floorBps) 10000
  let floorBinding := decide (floorTrea > modRwa)
  let effTrea := max modRwa floorTrea
  let cet1Ok := decide (cet1 * 10000 >= effTrea * CRR3_CET1_MIN_BPS)
  let tier1Ok := decide (tier1 * 10000 >= effTrea * CRR3_TIER1_MIN_BPS)
  let totalCapOk := decide (totalCap * 10000 >= effTrea * CRR3_TOTAL_CAP_MIN_BPS)
  let pillar1Ok := cet1Ok && tier1Ok && totalCapOk
  let cbrReqBps := CRR3_CET1_MIN_BPS + CRR3_CONSERVATION_BUFFER_BPS + clampNonNeg inp.extra_buffer_bps
  let mdaTriggered := decide (cet1 * 10000 < effTrea * cbrReqBps)
  let cet1Ratio := if effTrea == 0 then 100000 else nonnegDiv (cet1 * 10000) effTrea
  let tier1Ratio := if effTrea == 0 then 100000 else nonnegDiv (tier1 * 10000) effTrea
  let totalCapRatio := if effTrea == 0 then 100000 else nonnegDiv (totalCap * 10000) effTrea
  let leCapBps := if inp.is_gsii_to_gsii_exposure then CRR3_GSII_LARGE_EXP_CAP_BPS else CRR3_LARGE_EXP_CAP_BPS
  let maxExp := clampNonNeg inp.max_single_exposure_cents
  let leBreach := decide (maxExp * 10000 > tier1 * leCapBps)
  let crr3Breached := (!pillar1Ok) || leBreach
  let dq := evalDeonticQuery
    { rules := crr3DeonticRules crr3Breached inp.kwg_national_waiver_claimed
      doAction := 0
      omitAction := 1
      contestedDimK := 0
      epistemicMode := EpistemicMode.ofInt inp.epistemic_mode
      asOfYmd := 20261209
      enableLayerB := true
      enableLayerC := true }
  let strictForb := dq.doStatus.strictForbidden
  let euPreempted := crr3Breached && inp.kwg_national_waiver_claimed && strictForb && !dq.doStatus.strictPermitted
  { output_floor_bps := floorBps
    sme_adj_rwa_cents := smeAdjRwa
    sme_rwa_relief_cents := smeRelief
    floor_trea_cents := floorTrea
    effective_trea_cents := effTrea
    output_floor_binding := floorBinding
    cet1_ratio_bps := cet1Ratio
    tier1_ratio_bps := tier1Ratio
    total_cap_ratio_bps := totalCapRatio
    pillar1_compliant := pillar1Ok
    mda_restriction_triggered := mdaTriggered
    large_exposure_breach := leBreach
    eu_primacy_preempted_kwg := euPreempted
    deontic_strict_forbidden := strictForb }

-- =========================================================================
-- 2. WpHG (§§ 33, 40, 44, 63, 64, 80, 120)
-- =========================================================================

/-- § 33 Abs. 1 WpHG nine major shareholding thresholds (3%, 5%, 10%, 15%, 20%, 25%, 30%, 50%, 75%). -/
def wphg33Band (bps : Int) : Int :=
  (if bps >= 300 then 1 else 0) +
  (if bps >= 500 then 1 else 0) +
  (if bps >= 1000 then 1 else 0) +
  (if bps >= 1500 then 1 else 0) +
  (if bps >= 2000 then 1 else 0) +
  (if bps >= 2500 then 1 else 0) +
  (if bps >= 3000 then 1 else 0) +
  (if bps >= 5000 then 1 else 0) +
  (if bps >= 7500 then 1 else 0)

structure WphgInput where
  prev_voting_bps : Int
  curr_voting_bps : Int
  reported_voting_bps : Int
  is_initial_admission_33_2 : Bool
  notice_filed : Bool
  notice_trading_days_since_knowledge : Int
  issuer_publish_trading_days : Int
  fault_tier : Int
  cured_late : Bool
  is_investment_advice_64 : Bool
  is_retail_client : Bool
  conflict_disclosed_63_2 : Bool
  product_governance_ok_63_4 : Bool
  suitability_assessed_64_3 : Bool
  suitability_report_given_64_4 : Bool
  org_and_dora_ict_ok_80_1 : Bool
  annual_turnover_cents : Int
  deriving BEq

structure WphgOutput where
  prev_band : Int
  curr_band : Int
  threshold_crossed_33 : Bool
  notice_timely_33 : Bool
  issuer_publish_timely_40 : Bool
  voting_rights_suspended_44 : Bool
  extended_6m_suspension_44 : Bool
  dividend_claims_preserved_44_1_s2 : Bool
  mifid_conduct_breach : Bool
  max_corporate_fine_120_cents : Int
  deriving Repr, DecidableEq, BEq

def evalWphg (inp : WphgInput) : WphgOutput :=
  let prevC := clampBps inp.prev_voting_bps
  let currC := clampBps inp.curr_voting_bps
  let repC := clampBps inp.reported_voting_bps
  let prevB := wphg33Band prevC
  let currB := wphg33Band currC
  let crossed := (prevB != currB) || (inp.is_initial_admission_33_2 && decide (currC >= 300))
  let noticeTimely :=
    !crossed ||
      (inp.notice_filed &&
       decide (inp.notice_trading_days_since_knowledge >= 0) &&
       decide (inp.notice_trading_days_since_knowledge <= 4))
  let issuerTimely :=
    !crossed || !inp.notice_filed ||
      (decide (inp.issuer_publish_trading_days >= 0) &&
       decide (inp.issuer_publish_trading_days <= 3))
  let minorDevSafeHarbor :=
    inp.notice_filed &&
    (wphg33Band repC == currB) &&
    decide (absDiffInt repC currC * 10 < currC)
  let suspended := crossed && !noticeTimely && !inp.cured_late
  let ext6m :=
    crossed && !noticeTimely && decide (inp.fault_tier >= 2) && !minorDevSafeHarbor
  let divPreserved :=
    !crossed || noticeTimely || (inp.cured_late && decide (inp.fault_tier < 3))
  let mifidBreach :=
    !inp.conflict_disclosed_63_2 ||
    !inp.product_governance_ok_63_4 ||
    (inp.is_investment_advice_64 &&
      (!inp.suitability_assessed_64_3 || (inp.is_retail_client && !inp.suitability_report_given_64_4))) ||
    !inp.org_and_dora_ict_ok_80_1
  let fineTriggered :=
    ((crossed && !noticeTimely) || !issuerTimely || mifidBreach) && decide (inp.fault_tier >= 2)
  let maxFine :=
    if fineTriggered then
      max WPHG_120_MIN_CORP_FINE_CENTS (nonnegDiv (clampNonNeg inp.annual_turnover_cents) 20)
    else
      0
  { prev_band := prevB
    curr_band := currB
    threshold_crossed_33 := crossed
    notice_timely_33 := noticeTimely
    issuer_publish_timely_40 := issuerTimely
    voting_rights_suspended_44 := suspended
    extended_6m_suspension_44 := ext6m
    dividend_claims_preserved_44_1_s2 := divPreserved
    mifid_conduct_breach := mifidBreach
    max_corporate_fine_120_cents := maxFine }

-- =========================================================================
-- 3. KAGB (§§ 1, 2, 20, 44, 214, 285)
-- =========================================================================

structure KagbInput where
  is_collective_investment_1_1 : Bool
  is_ogaw_1_2 : Bool
  is_spezial_aif_only : Bool
  is_open_ended_publikums_aif : Bool
  uses_leverage : Bool
  redemption_lockup_years : Int
  aum_incl_leverage_cents : Int
  opted_into_full_kagb : Bool
  has_kagb20_license : Bool
  has_kagb44_registration : Bool
  risk_diversified_214 : Bool
  fair_value_determinable_285 : Bool
  leverage_bps : Int
  max_permitted_leverage_bps : Int
  deriving BEq

structure KagbOutput where
  kagb_regime_code : Int
  active_threshold_cents : Int
  full_license_20_required : Bool
  registration_44_only : Bool
  authorization_breach : Bool
  risk_diversification_breach_214 : Bool
  asset_valuation_breach_285 : Bool
  leverage_limit_breach : Bool
  deriving Repr, DecidableEq, BEq

def evalKagb (inp : KagbInput) : KagbOutput :=
  let aum := clampNonNeg inp.aum_incl_leverage_cents
  let unlev5y := !inp.uses_leverage && decide (inp.redemption_lockup_years >= 5)
  let thresh :=
    if !inp.is_collective_investment_1_1 || inp.is_ogaw_1_2 || !inp.is_spezial_aif_only || inp.opted_into_full_kagb then
      0
    else if unlev5y then
      KAGB_UNLEVERAGED_5Y_THRESHOLD_CENTS
    else
      KAGB_LEVERAGED_THRESHOLD_CENTS
  let reg44 :=
    inp.is_collective_investment_1_1 &&
    !inp.is_ogaw_1_2 &&
    inp.is_spezial_aif_only &&
    !inp.opted_into_full_kagb &&
    decide (aum <= thresh)
  let fullLic := inp.is_collective_investment_1_1 && !reg44
  let regimeCode : Int :=
    if !inp.is_collective_investment_1_1 then 0
    else if reg44 then 1
    else 2
  let authBreach :=
    (fullLic && !inp.has_kagb20_license) ||
    (reg44 && !inp.has_kagb44_registration && !inp.has_kagb20_license)
  let divBreach :=
    inp.is_collective_investment_1_1 && inp.is_open_ended_publikums_aif && !inp.risk_diversified_214
  let valBreach :=
    inp.is_collective_investment_1_1 && !inp.is_ogaw_1_2 && !inp.fair_value_determinable_285
  let levBreach :=
    inp.is_collective_investment_1_1 && inp.uses_leverage &&
      decide (clampNonNeg inp.leverage_bps > clampNonNeg inp.max_permitted_leverage_bps)
  { kagb_regime_code := regimeCode
    active_threshold_cents := thresh
    full_license_20_required := fullLic
    registration_44_only := reg44
    authorization_breach := authBreach
    risk_diversification_breach_214 := divBreach
    asset_valuation_breach_285 := valBreach
    leverage_limit_breach := levBreach }

-- =========================================================================
-- 4. VAG (§§ 89, 122, 134, 135 — Solvency II)
-- =========================================================================

structure VagInput where
  basic_own_funds_cents : Int
  ancillary_own_funds_approved_cents : Int
  scr_cents : Int
  mcr_cents : Int
  threatened_breach_3m : Bool
  eiopa_adverse_situation_134_4 : Bool
  detect_year : Int
  detect_month : Int
  detect_day : Int
  holiday_mask : Int
  bafin_notified_immediately : Bool
  deriving BEq

structure VagOutput where
  total_own_funds_cents : Int
  scr_ratio_bps : Int
  mcr_ratio_bps : Int
  scr_covered : Bool
  mcr_covered : Bool
  intervention_level : Int
  plan_submission_months : Int
  restore_deadline_months : Int
  plan_due_ymd : Int
  immediate_notify_breach : Bool
  deriving Repr, DecidableEq, BEq

def vagPlanDueDate (inp : VagInput) (planMonths : Int) : DateYMD :=
  let out := evalBgbDeadline
    { startYear := inp.detect_year
      startMonth := inp.detect_month
      startDay := inp.detect_day
      addMonths := planMonths
      extraHalfMonth := false
      extMonths := 0
      noncontigMonths := 0
      noncontigYears := 0
      fristKind := .ereignis187Abs1
      actKind := .declaration193
      holidayMask := inp.holiday_mask }
  { year := out.finalYear, month := out.finalMonth, day := out.finalDay }

def evalVag (inp : VagInput) : VagOutput :=
  let bof := clampNonNeg inp.basic_own_funds_cents
  let aof := clampNonNeg inp.ancillary_own_funds_approved_cents
  let totalOf := bof + aof
  let scr := clampNonNeg inp.scr_cents
  let mcr := clampNonNeg inp.mcr_cents
  let scrCov := decide (totalOf >= scr)
  let mcrCov := decide (bof >= mcr)
  let scrRatio := if scr == 0 then 100000 else nonnegDiv (totalOf * 10000) scr
  let mcrRatio := if mcr == 0 then 100000 else nonnegDiv (bof * 10000) mcr
  let level : Int :=
    if !mcrCov then 3
    else if !scrCov then 2
    else if inp.threatened_breach_3m then 1
    else 0
  let planMonths : Int :=
    if level == 3 then 1
    else if level == 2 then 2
    else 0
  let restoreMonths : Int :=
    if level == 3 then 3
    else if level == 2 then (if inp.eiopa_adverse_situation_134_4 then 84 else 6)
    else 0
  let planDue := vagPlanDueDate inp planMonths
  let notifyBreach := decide (level >= 1) && !inp.bafin_notified_immediately
  { total_own_funds_cents := totalOf
    scr_ratio_bps := scrRatio
    mcr_ratio_bps := mcrRatio
    scr_covered := scrCov
    mcr_covered := mcrCov
    intervention_level := level
    plan_submission_months := planMonths
    restore_deadline_months := restoreMonths
    plan_due_ymd := dateToYmd planDue
    immediate_notify_breach := notifyBreach }

-- =========================================================================
-- 5. VVG (§§ 19, 21, 28, 37, 38, 81) + BgbDeadlines + HortyPrecedent
-- =========================================================================

/-- Pinned BGH IV ZR insurance fault-proportionality precedent cases for `HortyPrecedent`. -/
def vvgHortyCases : List PrecedentCase :=
  [ { caseId := 401, proMask := 3, conMask := 1, verdict := .safe }
  , { caseId := 402, proMask := 5, conMask := 2, verdict := .safe }
  , { caseId := 403, proMask := 1, conMask := 6, verdict := .liable }
  , { caseId := 404, proMask := 0, conMask := 8, verdict := .liable } ]

structure VvgInput where
  claim_cents : Int
  disclosure_breach_19 : Bool
  disclosure_fault_tier : Int
  textform_warning_19_5 : Bool
  insurer_knew_fact_19_5 : Bool
  would_contract_other_terms_19_4 : Bool
  disclosure_breach_causal_21_2 : Bool
  years_since_contract_21_3 : Int
  obligation_breach_28 : Bool
  obligation_fault_tier : Int
  obligation_causal_28_3 : Bool
  post_claim_info_warning_28_4 : Bool
  insured_event_fault_tier_81 : Int
  gross_negligence_cut_bps : Int
  first_premium_unpaid_37 : Bool
  first_premium_fault_37 : Bool
  first_premium_warning_37_2 : Bool
  subseq_dunning_valid_38_1 : Bool
  subseq_grace_days_specified : Int
  dunning_year : Int
  dunning_month : Int
  dunning_day : Int
  claim_year : Int
  claim_month : Int
  claim_day : Int
  subseq_unpaid_at_claim : Bool
  holiday_mask_grace : Int
  holiday_mask_cure : Int
  horty_pro_mask : Int
  horty_con_mask : Int
  deriving BEq

structure VvgOutput where
  remedy_19_code : Int
  expiry_years_21_3 : Int
  disclosure_bars_payout : Bool
  first_premium_bars_payout : Bool
  subseq_premium_bars_payout : Bool
  grace_due_ymd : Int
  cancel_cure_due_ymd : Int
  cut_28_bps : Int
  cut_81_bps : Int
  total_reduction_bps : Int
  payout_cents : Int
  horty_classification_code : Int
  deriving Repr, DecidableEq, BEq

def vvg38GraceDate (inp : VvgInput) : DateYMD :=
  let raw := addDays { year := inp.dunning_year, month := inp.dunning_month, day := inp.dunning_day }
    (max 14 inp.subseq_grace_days_specified)
  bgb193Shift raw .declaration193 inp.holiday_mask_grace

def vvg38CureDate (graceShifted : DateYMD) (holidayMaskCure : Int) : DateYMD :=
  let out := evalBgbDeadline
    { startYear := graceShifted.year
      startMonth := graceShifted.month
      startDay := graceShifted.day
      addMonths := 1
      extraHalfMonth := false
      extMonths := 0
      noncontigMonths := 0
      noncontigYears := 0
      fristKind := .ereignis187Abs1
      actKind := .declaration193
      holidayMask := holidayMaskCure }
  { year := out.finalYear, month := out.finalMonth, day := out.finalDay }

def evalVvgCut28 (inp : VvgInput) : Int :=
  if !inp.obligation_breach_28 || !inp.post_claim_info_warning_28_4 then 0
  else if !inp.obligation_causal_28_3 && inp.obligation_fault_tier < 4 then 0
  else if inp.obligation_fault_tier >= 3 then 10000
  else if inp.obligation_fault_tier == 2 then clampBps inp.gross_negligence_cut_bps
  else 0

def evalVvgCut81 (inp : VvgInput) : Int :=
  if inp.insured_event_fault_tier_81 >= 3 then 10000
  else if inp.insured_event_fault_tier_81 == 2 then clampBps inp.gross_negligence_cut_bps
  else 0

def evalVvg (inp : VvgInput) : VvgOutput :=
  let expYears : Int := if inp.disclosure_fault_tier >= 3 then 10 else 5
  let expired21 := decide (inp.years_since_contract_21_3 >= expYears)
  let discActive :=
    inp.disclosure_breach_19 && inp.textform_warning_19_5 && !inp.insurer_knew_fact_19_5 && !expired21
  let remedy19 : Int :=
    if !discActive then 0
    else if inp.disclosure_fault_tier >= 3 then 3
    else if inp.disclosure_fault_tier == 2 && !inp.would_contract_other_terms_19_4 then 3
    else if inp.would_contract_other_terms_19_4 then 2
    else 1
  let discBars :=
    (remedy19 == 3) && (inp.disclosure_breach_causal_21_2 || decide (inp.disclosure_fault_tier >= 4))
  let firstPremBars :=
    inp.first_premium_unpaid_37 && inp.first_premium_fault_37 && inp.first_premium_warning_37_2
  let dunningEff :=
    inp.subseq_dunning_valid_38_1 && decide (inp.subseq_grace_days_specified >= 14)
  let graceDt := vvg38GraceDate inp
  let cureDt := vvg38CureDate graceDt inp.holiday_mask_cure
  let claimAfterGrace :=
    decide (daysFromCivil inp.claim_year inp.claim_month inp.claim_day >
            daysFromCivil graceDt.year graceDt.month graceDt.day)
  let subseqBars := dunningEff && inp.subseq_unpaid_at_claim && claimAfterGrace
  let cut28 := evalVvgCut28 inp
  let cut81 := evalVvgCut81 inp
  let totalRed : Int :=
    if discBars || firstPremBars || subseqBars then 10000
    else max cut28 cut81
  let payout := nonnegDiv (clampNonNeg inp.claim_cents * (10000 - totalRed)) 10000
  let hOut := evalHortyQuery vvgHortyCases
    (HortyPrecedent.normNonNeg inp.horty_pro_mask)
    (HortyPrecedent.normNonNeg inp.horty_con_mask)
  { remedy_19_code := remedy19
    expiry_years_21_3 := expYears
    disclosure_bars_payout := discBars
    first_premium_bars_payout := firstPremBars
    subseq_premium_bars_payout := subseqBars
    grace_due_ymd := dateToYmd graceDt
    cancel_cure_due_ymd := dateToYmd cureDt
    cut_28_bps := cut28
    cut_81_bps := cut81
    total_reduction_bps := totalRed
    payout_cents := payout
    horty_classification_code := hOut.classification.toInt }

-- =========================================================================
-- Universal Kernel Theorems (22 Theorems across CRR III, WpHG, KAGB, VAG, VVG)
-- =========================================================================

private theorem nonnegDiv_nonneg (num den : Int) : 0 <= nonnegDiv num den := by
  unfold nonnegDiv
  split
  · omega
  · have h : ¬(num <= 0 || den <= 0) := by assumption
    have hnum : 0 < num := by
      cases h1 : decide (num <= 0) <;> simp_all <;> omega
    have hden : 0 < den := by
      cases h2 : decide (den <= 0) <;> simp_all <;> omega
    have hq := Int.ediv_nonneg (by omega : 0 <= num) (by omega : 0 <= den)
    exact hq

private theorem nonnegDiv_scaled_le (x k : Int) (hx : 0 <= x) (_hk0 : 0 <= k) (hk1 : k <= 10000) :
    nonnegDiv (x * k) 10000 <= x := by
  unfold nonnegDiv
  split
  · exact hx
  · have h1 : 10000 * Int.ediv (x * k) 10000 + Int.emod (x * k) 10000 = x * k :=
      Int.ediv_add_emod (x * k) 10000
    have h2 : 0 <= Int.emod (x * k) 10000 := Int.emod_nonneg (x * k) (by omega)
    have hmul : x * k <= x * 10000 := Int.mul_le_mul_of_nonneg_left hk1 hx
    omega

private theorem step_monotone (t w y1 y2 : Int) (hw : 0 <= w) (h : y1 <= y2) :
    (if y1 >= t then w else 0) <= (if y2 >= t then w else 0) := by
  split <;> split <;> omega

private theorem step_bounds (t w y : Int) (hw : 0 <= w) :
    0 <= (if y >= t then w else 0) ∧ (if y >= t then w else 0) <= w := by
  split <;> omega

theorem crr3_output_floor_monotone (y1 y2 : Int) (h : y1 <= y2) :
    crr3OutputFloorBps y1 <= crr3OutputFloorBps y2 := by
  unfold crr3OutputFloorBps
  have h1 := step_monotone 2025 5000 y1 y2 (by omega) h
  have h2 := step_monotone 2026 500 y1 y2 (by omega) h
  have h3 := step_monotone 2027 500 y1 y2 (by omega) h
  have h4 := step_monotone 2028 500 y1 y2 (by omega) h
  have h5 := step_monotone 2029 500 y1 y2 (by omega) h
  have h6 := step_monotone 2030 250 y1 y2 (by omega) h
  omega

theorem crr3_output_floor_bounds (y : Int) :
    0 <= crr3OutputFloorBps y ∧ crr3OutputFloorBps y <= 7250 := by
  unfold crr3OutputFloorBps
  have h1 := step_bounds 2025 5000 y (by omega)
  have h2 := step_bounds 2026 500 y (by omega)
  have h3 := step_bounds 2027 500 y (by omega)
  have h4 := step_bounds 2028 500 y (by omega)
  have h5 := step_bounds 2029 500 y (by omega)
  have h6 := step_bounds 2030 250 y (by omega)
  omega

theorem crr3_output_floor_steady_state_2030 (y : Int) (hy : 2030 <= y) :
    crr3OutputFloorBps y = 7250 := by
  unfold crr3OutputFloorBps
  have h1 : y >= 2025 := by omega
  have h2 : y >= 2026 := by omega
  have h3 : y >= 2027 := by omega
  have h4 : y >= 2028 := by omega
  have h5 : y >= 2029 := by omega
  have h6 : y >= 2030 := by omega
  simp [h1, h2, h3, h4, h5, h6]

theorem crr3_sme_factor_non_increasing_rwa (inp : Crr3Input) :
    0 <= (evalCrr3 inp).sme_rwa_relief_cents := by
  unfold evalCrr3
  dsimp
  split
  · have h1 : 0 <= nonnegDiv (min (clampNonNeg inp.sme_qualifying_exposure_cents) CRR3_SME_THRESHOLD_CENTS * clampNonNeg inp.sme_risk_weight_bps) 10000 :=
      nonnegDiv_nonneg _ _
    have h2 : 0 <= nonnegDiv (max 0 (clampNonNeg inp.sme_qualifying_exposure_cents - CRR3_SME_THRESHOLD_CENTS) * clampNonNeg inp.sme_risk_weight_bps) 10000 :=
      nonnegDiv_nonneg _ _
    have hle1 := nonnegDiv_scaled_le
      (nonnegDiv (min (clampNonNeg inp.sme_qualifying_exposure_cents) CRR3_SME_THRESHOLD_CENTS * clampNonNeg inp.sme_risk_weight_bps) 10000)
      CRR3_SME_FACTOR_LOW_BPS h1 (by unfold CRR3_SME_FACTOR_LOW_BPS; omega) (by unfold CRR3_SME_FACTOR_LOW_BPS; omega)
    have hle2 := nonnegDiv_scaled_le
      (nonnegDiv (max 0 (clampNonNeg inp.sme_qualifying_exposure_cents - CRR3_SME_THRESHOLD_CENTS) * clampNonNeg inp.sme_risk_weight_bps) 10000)
      CRR3_SME_FACTOR_HIGH_BPS h2 (by unfold CRR3_SME_FACTOR_HIGH_BPS; omega) (by unfold CRR3_SME_FACTOR_HIGH_BPS; omega)
    omega
  · omega

theorem crr3_effective_trea_ge_floor (inp : Crr3Input) :
    (evalCrr3 inp).floor_trea_cents <= (evalCrr3 inp).effective_trea_cents := by
  unfold evalCrr3
  dsimp
  omega

theorem crr3_eu_primacy_preempts_kwg_waiver (mode : Int) :
    let dq := evalDeonticQuery
      { rules := crr3DeonticRules true true
        doAction := 0
        omitAction := 1
        contestedDimK := 0
        epistemicMode := EpistemicMode.ofInt mode
        asOfYmd := 20261209
        enableLayerB := true
        enableLayerC := true }
    dq.doStatus.strictForbidden = true ∧ dq.doStatus.strictPermitted = false := by
  dsimp
  cases h : EpistemicMode.ofInt mode <;> decide

theorem crr3_large_exposure_gsii_stricter (maxExp tier1 : Int) (ht : 0 <= tier1)
    (h25 : maxExp * 10000 > tier1 * CRR3_LARGE_EXP_CAP_BPS) :
    maxExp * 10000 > tier1 * CRR3_GSII_LARGE_EXP_CAP_BPS := by
  unfold CRR3_LARGE_EXP_CAP_BPS at h25
  unfold CRR3_GSII_LARGE_EXP_CAP_BPS
  omega

private theorem indicator_monotone (t b1 b2 : Int) (h : b1 <= b2) :
    (if b1 >= t then (1 : Int) else 0) <= (if b2 >= t then 1 else 0) := by
  split <;> split <;> omega

private theorem indicator_bounds (t b : Int) :
    0 <= (if b >= t then (1 : Int) else 0) ∧ (if b >= t then (1 : Int) else 0) <= 1 := by
  split <;> omega

theorem wphg33_band_monotone (b1 b2 : Int) (h : b1 <= b2) :
    wphg33Band b1 <= wphg33Band b2 := by
  unfold wphg33Band
  have h1 := indicator_monotone 300 b1 b2 h
  have h2 := indicator_monotone 500 b1 b2 h
  have h3 := indicator_monotone 1000 b1 b2 h
  have h4 := indicator_monotone 1500 b1 b2 h
  have h5 := indicator_monotone 2000 b1 b2 h
  have h6 := indicator_monotone 2500 b1 b2 h
  have h7 := indicator_monotone 3000 b1 b2 h
  have h8 := indicator_monotone 5000 b1 b2 h
  have h9 := indicator_monotone 7500 b1 b2 h
  omega

theorem wphg33_band_bounds (b : Int) :
    0 <= wphg33Band b ∧ wphg33Band b <= 9 := by
  unfold wphg33Band
  have h1 := indicator_bounds 300 b
  have h2 := indicator_bounds 500 b
  have h3 := indicator_bounds 1000 b
  have h4 := indicator_bounds 1500 b
  have h5 := indicator_bounds 2000 b
  have h6 := indicator_bounds 2500 b
  have h7 := indicator_bounds 3000 b
  have h8 := indicator_bounds 5000 b
  have h9 := indicator_bounds 7500 b
  omega

theorem wphg44_timely_notice_preserves_voting_rights (inp : WphgInput)
    (hTimely : (evalWphg inp).notice_timely_33 = true) :
    (evalWphg inp).voting_rights_suspended_44 = false ∧
    (evalWphg inp).extended_6m_suspension_44 = false := by
  unfold evalWphg at hTimely ⊢
  dsimp only at hTimely ⊢
  rw [hTimely]
  simp

theorem wphg44_non_intentional_cure_preserves_dividends (inp : WphgInput)
    (hCure : inp.cured_late = true) (hFault : inp.fault_tier < 3) :
    (evalWphg inp).dividend_claims_preserved_44_1_s2 = true := by
  unfold evalWphg
  dsimp
  simp [hCure, hFault]

theorem wphg44_minor_deviation_blocks_6m_extension (inp : WphgInput)
    (hFiled : inp.notice_filed = true)
    (hBand : wphg33Band (clampBps inp.reported_voting_bps) = wphg33Band (clampBps inp.curr_voting_bps))
    (hDev : absDiffInt (clampBps inp.reported_voting_bps) (clampBps inp.curr_voting_bps) * 10 < clampBps inp.curr_voting_bps) :
    (evalWphg inp).extended_6m_suspension_44 = false := by
  unfold evalWphg
  dsimp
  simp [hFiled, hBand, hDev]

theorem kagb_ogaw_always_requires_full_license (inp : KagbInput)
    (hColl : inp.is_collective_investment_1_1 = true)
    (hOgaw : inp.is_ogaw_1_2 = true) :
    (evalKagb inp).full_license_20_required = true ∧
    (evalKagb inp).kagb_regime_code = 2 := by
  unfold evalKagb
  dsimp
  simp [hColl, hOgaw]

theorem kagb_unleveraged_5y_threshold_strictly_exceeds_leveraged :
    KAGB_LEVERAGED_THRESHOLD_CENTS < KAGB_UNLEVERAGED_5Y_THRESHOLD_CENTS := by
  decide

theorem kagb_full_license_never_auth_breach (inp : KagbInput)
    (hLic : inp.has_kagb20_license = true) :
    (evalKagb inp).authorization_breach = false := by
  unfold evalKagb
  dsimp
  simp [hLic]

theorem vag_mcr_breach_dominates_ladder (inp : VagInput)
    (hMcr : clampNonNeg inp.basic_own_funds_cents < clampNonNeg inp.mcr_cents) :
    (evalVag inp).mcr_covered = false ∧
    (evalVag inp).intervention_level = 3 ∧
    (evalVag inp).plan_submission_months = 1 := by
  unfold evalVag
  dsimp
  have hFalse : decide (clampNonNeg inp.basic_own_funds_cents >= clampNonNeg inp.mcr_cents) = false := by
    simp; omega
  simp [hFalse]

theorem vag_plan_deadline_never_weekend (inp : VagInput) (planMonths : Int) :
    let d := vagPlanDueDate inp planMonths
    weekdaySun0 d ≠ 0 ∧ weekdaySun0 d ≠ 6 := by
  unfold vagPlanDueDate evalBgbDeadline
  dsimp
  exact bgb_193_always_workday _ inp.holiday_mask

private theorem clampBps_bounds (x : Int) : 0 <= clampBps x ∧ clampBps x <= 10000 := by
  unfold clampBps
  split
  · omega
  · split <;> omega

private theorem evalVvgCut28_bounds (inp : VvgInput) :
    0 <= evalVvgCut28 inp ∧ evalVvgCut28 inp <= 10000 := by
  unfold evalVvgCut28
  have hcb := clampBps_bounds inp.gross_negligence_cut_bps
  split; · omega
  split; · omega
  split; · omega
  split <;> omega

private theorem evalVvgCut81_bounds (inp : VvgInput) :
    0 <= evalVvgCut81 inp ∧ evalVvgCut81 inp <= 10000 := by
  unfold evalVvgCut81
  have hcb := clampBps_bounds inp.gross_negligence_cut_bps
  split; · omega
  split <;> omega

theorem vvg_intent_81_yields_zero_payout (inp : VvgInput)
    (hIntent : inp.insured_event_fault_tier_81 >= 3) :
    (evalVvg inp).cut_81_bps = 10000 ∧ (evalVvg inp).payout_cents = 0 := by
  have hCut81 : evalVvgCut81 inp = 10000 := by
    unfold evalVvgCut81
    simp [hIntent]
  have hCut28 := evalVvgCut28_bounds inp
  unfold evalVvg
  dsimp only
  rw [hCut81]
  constructor
  · rfl
  · have hMax : max (evalVvgCut28 inp) 10000 = 10000 := by omega
    rw [hMax]
    split <;> simp [nonnegDiv]

theorem vvg_non_causal_non_fraud_28_zero_cut (inp : VvgInput)
    (hNonCausal : inp.obligation_causal_28_3 = false)
    (hNoFraud : inp.obligation_fault_tier < 4) :
    (evalVvg inp).cut_28_bps = 0 := by
  unfold evalVvg evalVvgCut28
  dsimp only
  split
  · rfl
  · simp [hNonCausal, hNoFraud]

theorem vvg_missing_warning_19_5_bars_remedy (inp : VvgInput)
    (hNoWarn : inp.textform_warning_19_5 = false) :
    (evalVvg inp).remedy_19_code = 0 ∧ (evalVvg inp).disclosure_bars_payout = false := by
  unfold evalVvg
  dsimp only
  simp [hNoWarn]

theorem vvg_payout_bounded_by_claim (inp : VvgInput) :
    0 <= (evalVvg inp).payout_cents ∧ (evalVvg inp).payout_cents <= clampNonNeg inp.claim_cents := by
  have hClaim : 0 <= clampNonNeg inp.claim_cents := by unfold clampNonNeg; split <;> omega
  have hC28 := evalVvgCut28_bounds inp
  have hC81 := evalVvgCut81_bounds inp
  unfold evalVvg
  dsimp only
  constructor
  · exact nonnegDiv_nonneg _ _
  · apply nonnegDiv_scaled_le (clampNonNeg inp.claim_cents) _ hClaim
    · split <;> omega
    · split <;> omega

theorem vvg_grace_deadline_never_weekend (inp : VvgInput) :
    let d := vvg38GraceDate inp
    weekdaySun0 d ≠ 0 ∧ weekdaySun0 d ≠ 6 := by
  unfold vvg38GraceDate
  dsimp only
  exact bgb_193_always_workday _ inp.holiday_mask_grace

end NormVM.CapitalInsurance2026
