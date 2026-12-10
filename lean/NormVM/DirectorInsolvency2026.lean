-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DeonticCore
import NormVM.HortyPrecedent
import NormVM.BgbDeadlines

namespace NormVM.DirectorInsolvency2026

open NormVM.BgbDeadlines
open NormVM.DeonticCore
open NormVM.HortyPrecedent

def SANINSFOG_EFFECTIVE_YMD : Int := 20210101
def INSO_15A_ILLIQUIDITY_DAYS : Int := 21
def INSO_15A_OVERINDEBTEDNESS_DAYS : Int := 42
def INSO_17_BPS_NUM : Int := 1
def INSO_17_BPS_DEN : Int := 10

def ACT_PAY_SV : Nat := 0
def ACT_PAY_TAX : Nat := 1
def ACT_UPSTREAM : Nat := 3
def ACT_FILE_15A : Nat := 4

def CONTESTED_DIM_K : Int := 5
def TOTAL_CORNERS : Int := 32

structure DirectorInsolvencyInput where
  due_obligations_cents : Int
  liquid_assets_3w_cents : Int
  liquidity_gap_duration_days : Int
  assets_cents : Int
  liabilities_cents : Int
  subordinated_loans_19_2_cents : Int
  fortfuehrungsprognose_positive : Bool
  share_capital_cents : Int
  equity_cents : Int
  upstream_payment_cents : Int
  upstream_adequate_consideration : Bool
  charter_authorizes_upstream : Bool
  trigger_year : Int
  trigger_month : Int
  trigger_day : Int
  days_since_insolvency : Int
  holiday_mask : Int
  petition_filed : Bool
  provisional_admin_appointed : Bool
  provisional_admin_consent : Bool
  restructuring_measures_viable : Bool
  restructuring_plan_certified : Bool
  sv_contribution_due_cents : Int
  sv_due_date_contested : Bool
  tax_claim_due_cents : Int
  self_disclosure_266a6_filed : Bool
  insolvency_opened_or_non_fault_rejection : Bool
  as_of_ymd : Int
  epistemic_mode : Int
  enable_layer_b : Bool
  enable_layer_c : Bool
  sorgfalt_epistemic : Int
  disclosure_266a6_epistemic : Int
  upstream_consideration_epistemic : Int
  creditor_deferral_epistemic : Int
  deriving Inhabited

def eqDirectorInsolvencyInput (a b : DirectorInsolvencyInput) : Bool :=
  a.due_obligations_cents == b.due_obligations_cents &&
  a.liquid_assets_3w_cents == b.liquid_assets_3w_cents &&
  a.liquidity_gap_duration_days == b.liquidity_gap_duration_days &&
  a.assets_cents == b.assets_cents &&
  a.liabilities_cents == b.liabilities_cents &&
  a.subordinated_loans_19_2_cents == b.subordinated_loans_19_2_cents &&
  a.fortfuehrungsprognose_positive == b.fortfuehrungsprognose_positive &&
  a.share_capital_cents == b.share_capital_cents &&
  a.equity_cents == b.equity_cents &&
  a.upstream_payment_cents == b.upstream_payment_cents &&
  a.upstream_adequate_consideration == b.upstream_adequate_consideration &&
  a.charter_authorizes_upstream == b.charter_authorizes_upstream &&
  a.trigger_year == b.trigger_year &&
  a.trigger_month == b.trigger_month &&
  a.trigger_day == b.trigger_day &&
  a.days_since_insolvency == b.days_since_insolvency &&
  a.holiday_mask == b.holiday_mask &&
  a.petition_filed == b.petition_filed &&
  a.provisional_admin_appointed == b.provisional_admin_appointed &&
  a.provisional_admin_consent == b.provisional_admin_consent &&
  a.restructuring_measures_viable == b.restructuring_measures_viable &&
  a.restructuring_plan_certified == b.restructuring_plan_certified &&
  a.sv_contribution_due_cents == b.sv_contribution_due_cents &&
  a.sv_due_date_contested == b.sv_due_date_contested &&
  a.tax_claim_due_cents == b.tax_claim_due_cents &&
  a.self_disclosure_266a6_filed == b.self_disclosure_266a6_filed &&
  a.insolvency_opened_or_non_fault_rejection == b.insolvency_opened_or_non_fault_rejection &&
  a.as_of_ymd == b.as_of_ymd &&
  a.epistemic_mode == b.epistemic_mode &&
  a.enable_layer_b == b.enable_layer_b &&
  a.enable_layer_c == b.enable_layer_c &&
  a.sorgfalt_epistemic == b.sorgfalt_epistemic &&
  a.disclosure_266a6_epistemic == b.disclosure_266a6_epistemic &&
  a.upstream_consideration_epistemic == b.upstream_consideration_epistemic &&
  a.creditor_deferral_epistemic == b.creditor_deferral_epistemic

theorem eqDirectorInsolvencyInput_iff (a b : DirectorInsolvencyInput) :
    eqDirectorInsolvencyInput a b = true ↔ a = b := by
  cases a; cases b
  simp only [eqDirectorInsolvencyInput, Bool.and_eq_true, beq_iff_eq, DirectorInsolvencyInput.mk.injEq, and_assoc]

instance : DecidableEq DirectorInsolvencyInput := fun a b =>
  if h : eqDirectorInsolvencyInput a b = true then isTrue ((eqDirectorInsolvencyInput_iff a b).mp h)
  else isFalse (fun heq => h ((eqDirectorInsolvencyInput_iff a b).mpr heq))

instance : BEq DirectorInsolvencyInput := ⟨eqDirectorInsolvencyInput⟩

structure DirectorInsolvencyOutput where
  liquidity_gap_cents : Int
  liquidity_gap_bps : Int
  gap_ge_10pct : Bool
  liquidity_margin_cents : Int
  illiquid_17 : Bool
  over_indebted_19 : Bool
  insolvency_occurred : Bool
  hgb_268_3_uncovered_deficit : Bool
  gmbhg_49_3_half_capital_loss : Bool
  gmbhg_30_stammkapital_breach : Bool
  stammkapital_margin_cents : Int
  half_capital_margin_cents : Int
  base_limit_days : Int
  raw_deadline_ymd : Int
  shifted_deadline_ymd : Int
  bgb193_shift_days : Int
  filing_margin_days_strict : Int
  filing_margin_days_shifted : Int
  pre_saninsfog_regime : Bool
  charter_clause_defeated_by_statute : Bool
  ctd_266a6_active : Bool
  safe_corners_sv_count : Int
  double_bind_corners_count : Int
  tax_shield_corners_count : Int
  upstream_liable_corners_count : Int
  universally_safe_all_32_corners : Bool
  sv_double_bind_strict : Bool
  sv_double_bind_possible : Bool
  deontic_sv_strict_double_bind : Bool
  deontic_sv_possible_double_bind : Bool
  deontic_tax_shielded_strict : Bool
  deontic_upstream_forbidden_strict : Bool
  horty_illiquidity_cls : Int
  horty_sorgfalt_cls : Int
  horty_sorgfalt_delta_cost : Int
  horty_criminal_cls : Int
  missing_evidence_mask : Int
  missing_evidence_count : Int
  deriving Inhabited

def eqDirectorInsolvencyOutput (a b : DirectorInsolvencyOutput) : Bool :=
  a.liquidity_gap_cents == b.liquidity_gap_cents &&
  a.liquidity_gap_bps == b.liquidity_gap_bps &&
  a.gap_ge_10pct == b.gap_ge_10pct &&
  a.liquidity_margin_cents == b.liquidity_margin_cents &&
  a.illiquid_17 == b.illiquid_17 &&
  a.over_indebted_19 == b.over_indebted_19 &&
  a.insolvency_occurred == b.insolvency_occurred &&
  a.hgb_268_3_uncovered_deficit == b.hgb_268_3_uncovered_deficit &&
  a.gmbhg_49_3_half_capital_loss == b.gmbhg_49_3_half_capital_loss &&
  a.gmbhg_30_stammkapital_breach == b.gmbhg_30_stammkapital_breach &&
  a.stammkapital_margin_cents == b.stammkapital_margin_cents &&
  a.half_capital_margin_cents == b.half_capital_margin_cents &&
  a.base_limit_days == b.base_limit_days &&
  a.raw_deadline_ymd == b.raw_deadline_ymd &&
  a.shifted_deadline_ymd == b.shifted_deadline_ymd &&
  a.bgb193_shift_days == b.bgb193_shift_days &&
  a.filing_margin_days_strict == b.filing_margin_days_strict &&
  a.filing_margin_days_shifted == b.filing_margin_days_shifted &&
  a.pre_saninsfog_regime == b.pre_saninsfog_regime &&
  a.charter_clause_defeated_by_statute == b.charter_clause_defeated_by_statute &&
  a.ctd_266a6_active == b.ctd_266a6_active &&
  a.safe_corners_sv_count == b.safe_corners_sv_count &&
  a.double_bind_corners_count == b.double_bind_corners_count &&
  a.tax_shield_corners_count == b.tax_shield_corners_count &&
  a.upstream_liable_corners_count == b.upstream_liable_corners_count &&
  a.universally_safe_all_32_corners == b.universally_safe_all_32_corners &&
  a.sv_double_bind_strict == b.sv_double_bind_strict &&
  a.sv_double_bind_possible == b.sv_double_bind_possible &&
  a.deontic_sv_strict_double_bind == b.deontic_sv_strict_double_bind &&
  a.deontic_sv_possible_double_bind == b.deontic_sv_possible_double_bind &&
  a.deontic_tax_shielded_strict == b.deontic_tax_shielded_strict &&
  a.deontic_upstream_forbidden_strict == b.deontic_upstream_forbidden_strict &&
  a.horty_illiquidity_cls == b.horty_illiquidity_cls &&
  a.horty_sorgfalt_cls == b.horty_sorgfalt_cls &&
  a.horty_sorgfalt_delta_cost == b.horty_sorgfalt_delta_cost &&
  a.horty_criminal_cls == b.horty_criminal_cls &&
  a.missing_evidence_mask == b.missing_evidence_mask &&
  a.missing_evidence_count == b.missing_evidence_count

theorem eqDirectorInsolvencyOutput_iff (a b : DirectorInsolvencyOutput) :
    eqDirectorInsolvencyOutput a b = true ↔ a = b := by
  cases a; cases b
  simp only [eqDirectorInsolvencyOutput, Bool.and_eq_true, beq_iff_eq, DirectorInsolvencyOutput.mk.injEq, and_assoc]

instance : DecidableEq DirectorInsolvencyOutput := fun a b =>
  if h : eqDirectorInsolvencyOutput a b = true then isTrue ((eqDirectorInsolvencyOutput_iff a b).mp h)
  else isFalse (fun heq => h ((eqDirectorInsolvencyOutput_iff a b).mpr heq))

instance : BEq DirectorInsolvencyOutput := ⟨eqDirectorInsolvencyOutput⟩

structure SurvivalPlanOutput where
  found : Bool
  action_mask : Int
  total_cost_cents : Int
  safe_corners_before : Int
  safe_corners_after : Int
  double_bind_corners_after : Int
  universally_safe_after : Bool
  deriving DecidableEq, Repr, Inhabited

def clampInt (x lo hi : Int) : Int :=
  min hi (max lo x)

def normEp (x : Int) : Int :=
  if 0 ≤ x && x ≤ 3 then x else 0

def burdenOk (ep mode : Int) : Bool :=
  if ep == 3 then true
  else if ep == 1 || ep == 2 then mode == 0
  else false

def gapCents (due liq : Int) : Int :=
  max 0 (due - liq)

def minSafeLiq (due : Int) : Int :=
  if due ≤ 0 then 0 else due - Int.ediv (due - 1) 10

def gapGe10Pct (due liq : Int) : Bool :=
  (due > 0) && (gapCents due liq * 10 ≥ due)

def liquidityMarginCents (due liq : Int) : Int :=
  if due ≤ 0 then max 0 liq else max 0 liq - minSafeLiq due

def bitNat (n : Nat) (b : Bool) : Nat :=
  if b then 1 <<< n else 0

def popcount4 (m : Nat) : Int :=
  (if Nat.testBit m 0 then 1 else 0) +
  (if Nat.testBit m 1 then 1 else 0) +
  (if Nat.testBit m 2 then 1 else 0) +
  (if Nat.testBit m 3 then 1 else 0)

structure CornerParams where
  base_limit_days : Int
  bgb193_shift_days : Int
  insolvency_occurred : Bool
  days_elapsed : Int
  petition_filed : Bool
  restructuring_plan_certified : Bool
  sorgfalt_ok : Bool
  sv_due : Int
  sv_due_date_contested : Bool
  disc_ok : Bool
  pre_saninsfog_regime : Bool
  provisional_admin_consent : Bool
  enable_layer_b : Bool
  tax_due : Int
  insolvency_opened_or_non_fault_rejection : Bool
  provisional_admin_appointed : Bool
  up_pay : Int
  up_cons_ok : Bool
  illiquid_17 : Bool
  gmbhg_30_stammkapital_breach : Bool
  deriving Inhabited

structure CornerResult where
  safe : Bool
  doubleBind : Bool
  taxShield : Bool
  upstreamLiable : Bool
  deriving DecidableEq, Repr

structure CornerSummary where
  safeCorners : Int
  doubleBindCorners : Int
  taxShieldCorners : Int
  upstreamLiableCorners : Int
  deriving DecidableEq, Repr, Inhabited

def evalOneCorner (p : CornerParams) (mask : Nat) : CornerResult :=
  let c0 := Nat.testBit mask 0
  let c1 := Nat.testBit mask 1
  let c2 := Nat.testBit mask 2
  let c3 := Nat.testBit mask 3
  let c4 := Nat.testBit mask 4
  let effective_limit := p.base_limit_days + (if c1 then p.bgb193_shift_days else 0)
  let deadline_past := p.insolvency_occurred && (p.days_elapsed > effective_limit)
  let deadline_expired := p.insolvency_occurred && !p.petition_filed &&
    ((p.days_elapsed > effective_limit) || (c2 && !p.restructuring_plan_certified && (p.days_elapsed > 0)))
  let timely_window := p.insolvency_occurred && !deadline_past && !deadline_expired
  let sorgfalt_s2 := timely_window && p.sorgfalt_ok && (!c2 || p.restructuring_plan_certified || p.petition_filed)
  let pay_sv_obligation := (p.sv_due > 0) && (c3 || !p.sv_due_date_contested) && !p.disc_ok
  let sv_privileged :=
    if p.pre_saninsfog_regime then
      (p.petition_filed && p.provisional_admin_consent) || (p.enable_layer_b && sorgfalt_s2)
    else
      (p.petition_filed && p.provisional_admin_consent) ||
      (p.enable_layer_b && c0 && timely_window && (p.petition_filed || sorgfalt_s2))
  let pay_sv_forbidden := p.insolvency_occurred && (p.sv_due > 0) && !sv_privileged
  let pay_tax_exempt_15b8 :=
    if p.pre_saninsfog_regime then
      false
    else
      let s1_tax := timely_window
      let s2_tax := p.petition_filed && p.provisional_admin_appointed
      p.insolvency_occurred && (p.tax_due > 0) && p.insolvency_opened_or_non_fault_rejection && (s1_tax || s2_tax)
  let pay_sv_double_bind := pay_sv_obligation && pay_sv_forbidden
  let tax_exposure := p.insolvency_occurred && (p.tax_due > 0) && !pay_tax_exempt_15b8
  let upstream_liable :=
    if !c4 then
      (p.up_pay > 0) && !p.up_cons_ok && p.illiquid_17 && !sorgfalt_s2
    else if !c2 then
      (p.up_pay > 0) && !p.up_cons_ok && (p.illiquid_17 || (p.gmbhg_30_stammkapital_breach && !sorgfalt_s2))
    else
      (p.up_pay > 0) && !p.up_cons_ok && (p.illiquid_17 || p.gmbhg_30_stammkapital_breach || p.insolvency_occurred)
  let corner_sv_safe := !pay_sv_double_bind && !tax_exposure && !upstream_liable
  { safe := corner_sv_safe
    doubleBind := pay_sv_double_bind
    taxShield := pay_tax_exempt_15b8
    upstreamLiable := upstream_liable }

def evalCornersAux (p : CornerParams) : Nat → CornerSummary → CornerSummary
  | 0, acc => acc
  | n + 1, acc =>
      let res := evalOneCorner p n
      evalCornersAux p n
        { safeCorners := acc.safeCorners + (if res.safe then 1 else 0)
          doubleBindCorners := acc.doubleBindCorners + (if res.doubleBind then 1 else 0)
          taxShieldCorners := acc.taxShieldCorners + (if res.taxShield then 1 else 0)
          upstreamLiableCorners := acc.upstreamLiableCorners + (if res.upstreamLiable then 1 else 0) }

def HORTY_SPACE_1_CASES : List PrecedentCase :=
  [ { caseId := 101, proMask := 3, conMask := 0, verdict := .safe },
    { caseId := 102, proMask := 0, conMask := 3, verdict := .liable },
    { caseId := 103, proMask := 0, conMask := 5, verdict := .liable } ]

def HORTY_SPACE_2_CASES : List PrecedentCase :=
  [ { caseId := 201, proMask := 11, conMask := 0, verdict := .safe },
    { caseId := 202, proMask := 11, conMask := 0, verdict := .safe },
    { caseId := 203, proMask := 0, conMask := 5, verdict := .liable } ]

def HORTY_SPACE_3_CASES : List PrecedentCase :=
  [ { caseId := 301, proMask := 0, conMask := 7, verdict := .liable },
    { caseId := 302, proMask := 10, conMask := 1, verdict := .safe } ]

def buildCornerParams (inp : DirectorInsolvencyInput) : CornerParams :=
  let due := max 0 inp.due_obligations_cents
  let liq := max 0 inp.liquid_assets_3w_cents
  let liq_days := max 0 inp.liquidity_gap_duration_days
  let assets := max 0 inp.assets_cents
  let liab := max 0 inp.liabilities_cents
  let sub19_2 := max 0 inp.subordinated_loans_19_2_cents
  let share_cap := max 1 inp.share_capital_cents
  let equity := inp.equity_cents
  let up_pay := max 0 inp.upstream_payment_cents
  let sv_due := max 0 inp.sv_contribution_due_cents
  let tax_due := max 0 inp.tax_claim_due_cents
  let trig_y := clampInt inp.trigger_year 1900 2400
  let trig_m := clampInt inp.trigger_month 1 12
  let trig_d := clampInt inp.trigger_day 1 (daysInMonth trig_y trig_m)
  let days_elapsed := max 0 inp.days_since_insolvency
  let hmask := clampInt inp.holiday_mask 0 255
  let as_of := max 0 inp.as_of_ymd
  let ep_mode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let eff_sorgfalt_ep := normEp inp.sorgfalt_epistemic
  let eff_disc_ep := if inp.self_disclosure_266a6_filed then normEp inp.disclosure_266a6_epistemic else 0
  let eff_up_ep := if inp.upstream_adequate_consideration then normEp inp.upstream_consideration_epistemic else 0
  let eff_defer_ep := normEp inp.creditor_deferral_epistemic
  let gap_ge_10pct := gapGe10Pct due liq
  let illiquid_17 := gap_ge_10pct && (liq_days > 21) && !burdenOk eff_defer_ep ep_mode
  let net_liab := max 0 (liab - sub19_2)
  let over_indebted_19 := (assets < net_liab) && !inp.fortfuehrungsprognose_positive
  let insolvency_occurred := illiquid_17 || over_indebted_19
  let stammkapital_margin_cents := equity - up_pay - share_cap
  let gmbhg_30_stammkapital_breach := (up_pay > 0) && (stammkapital_margin_cents < 0)
  let base_limit_days : Int := if !insolvency_occurred then 0 else if illiquid_17 then 21 else 42
  let trig_date : DateYMD := { year := trig_y, month := trig_m, day := trig_d }
  let raw_date := addDays trig_date base_limit_days
  let shifted_date := if !insolvency_occurred then raw_date else bgb193Shift raw_date .declaration193 hmask
  let bgb193_shift_days :=
    daysFromCivil shifted_date.year shifted_date.month shifted_date.day -
    daysFromCivil raw_date.year raw_date.month raw_date.day
  let pre_saninsfog_regime := as_of < SANINSFOG_EFFECTIVE_YMD
  let sorgfalt_ok := inp.restructuring_measures_viable && burdenOk eff_sorgfalt_ep ep_mode
  let disc_ok := inp.self_disclosure_266a6_filed && burdenOk eff_disc_ep ep_mode
  let up_cons_ok := inp.upstream_adequate_consideration && burdenOk eff_up_ep ep_mode
  { base_limit_days := base_limit_days
    bgb193_shift_days := bgb193_shift_days
    insolvency_occurred := insolvency_occurred
    days_elapsed := days_elapsed
    petition_filed := inp.petition_filed
    restructuring_plan_certified := inp.restructuring_plan_certified
    sorgfalt_ok := sorgfalt_ok
    sv_due := sv_due
    sv_due_date_contested := inp.sv_due_date_contested
    disc_ok := disc_ok
    pre_saninsfog_regime := pre_saninsfog_regime
    provisional_admin_consent := inp.provisional_admin_consent
    enable_layer_b := inp.enable_layer_b
    tax_due := tax_due
    insolvency_opened_or_non_fault_rejection := inp.insolvency_opened_or_non_fault_rejection
    provisional_admin_appointed := inp.provisional_admin_appointed
    up_pay := up_pay
    up_cons_ok := up_cons_ok
    illiquid_17 := illiquid_17
    gmbhg_30_stammkapital_breach := gmbhg_30_stammkapital_breach }

def buildCluster1DeonticRules (inp : DirectorInsolvencyInput) : List NormRule :=
  let due := max 0 inp.due_obligations_cents
  let liq := max 0 inp.liquid_assets_3w_cents
  let liq_days := max 0 inp.liquidity_gap_duration_days
  let assets := max 0 inp.assets_cents
  let liab := max 0 inp.liabilities_cents
  let sub19_2 := max 0 inp.subordinated_loans_19_2_cents
  let share_cap := max 1 inp.share_capital_cents
  let equity := inp.equity_cents
  let up_pay := max 0 inp.upstream_payment_cents
  let sv_due := max 0 inp.sv_contribution_due_cents
  let tax_due := max 0 inp.tax_claim_due_cents
  let trig_y := clampInt inp.trigger_year 1900 2400
  let trig_m := clampInt inp.trigger_month 1 12
  let trig_d := clampInt inp.trigger_day 1 (daysInMonth trig_y trig_m)
  let days_elapsed := max 0 inp.days_since_insolvency
  let hmask := clampInt inp.holiday_mask 0 255
  let ep_mode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let eff_sorgfalt_ep := normEp inp.sorgfalt_epistemic
  let eff_disc_ep := if inp.self_disclosure_266a6_filed then normEp inp.disclosure_266a6_epistemic else 0
  let eff_up_ep := if inp.upstream_adequate_consideration then normEp inp.upstream_consideration_epistemic else 0
  let eff_defer_ep := normEp inp.creditor_deferral_epistemic
  let gap_ge_10pct := gapGe10Pct due liq
  let illiquid_17 := gap_ge_10pct && (liq_days > 21) && !burdenOk eff_defer_ep ep_mode
  let net_liab := max 0 (liab - sub19_2)
  let over_indebted_19 := (assets < net_liab) && !inp.fortfuehrungsprognose_positive
  let insolvency_occurred := illiquid_17 || over_indebted_19
  let stammkapital_margin_cents := equity - up_pay - share_cap
  let gmbhg_30_stammkapital_breach := (up_pay > 0) && (stammkapital_margin_cents < 0)
  let base_limit_days : Int := if !insolvency_occurred then 0 else if illiquid_17 then 21 else 42
  let trig_date : DateYMD := { year := trig_y, month := trig_m, day := trig_d }
  let raw_date := addDays trig_date base_limit_days
  let shifted_date := if !insolvency_occurred then raw_date else bgb193Shift raw_date .declaration193 hmask
  let bgb193_shift_days :=
    daysFromCivil shifted_date.year shifted_date.month shifted_date.day -
    daysFromCivil raw_date.year raw_date.month raw_date.day
  let up_cons_ok := inp.upstream_adequate_consideration && burdenOk eff_up_ep ep_mode
  let admin_cons := inp.petition_filed && inp.provisional_admin_consent
  let disc_premise : Int := if sv_due > 0 && inp.self_disclosure_266a6_filed then eff_disc_ep else 0
  let sorg_premise : Int :=
    if insolvency_occurred && sv_due > 0 && inp.restructuring_measures_viable &&
       days_elapsed ≤ base_limit_days + bgb193_shift_days then
      eff_sorgfalt_ep
    else
      0
  let r6_eid : Nat := if sorg_premise == 3 then 0 else 10
  let r8_premise : Int :=
    if insolvency_occurred && sv_due > 0 && days_elapsed ≤ base_limit_days &&
       inp.restructuring_measures_viable then
      eff_sorgfalt_ep
    else
      0
  let sv_ins := insolvency_occurred && sv_due > 0
  [ { ruleId := 1
      modality := .forbidden
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if sv_ins then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 20210101
      validToYmd := 99991231 },
    { ruleId := 2
      modality := .forbidden
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if sv_ins then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 20201231 },
    { ruleId := 3
      modality := .obligated
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if sv_due == 0 then .knownFalse else if inp.sv_due_date_contested then .contested 3 else .knownTrue
      premiseEnvId := if sv_due == 0 then 0 else if inp.sv_due_date_contested then 3 else 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 4
      modality := .permitted
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := [3]
      isContestedBridge := false
      premise := EpistemicVal.ofInts disc_premise 11 1
      premiseEnvId := 11
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 5
      modality := .permitted
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := [1, 7]
      isContestedBridge := false
      premise := if sv_ins && admin_cons then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 20210101
      validToYmd := 99991231 },
    { ruleId := 6
      modality := .permitted
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := [1]
      isContestedBridge := (sorg_premise == 3)
      premise := EpistemicVal.ofInts sorg_premise r6_eid 1
      premiseEnvId := r6_eid
      beneficiary := .respondent
      ruleLayer := .layerBRichterrecht
      validFromYmd := 20210101
      validToYmd := 99991231 },
    { ruleId := 7
      modality := .forbidden
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := [6]
      isContestedBridge := false
      premise := if sv_ins && !inp.petition_filed && (days_elapsed > base_limit_days) then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 20210101
      validToYmd := 99991231 },
    { ruleId := 8
      modality := .permitted
      targetAction := ACT_PAY_SV
      priorityRank := 2500
      defeats := [2]
      isContestedBridge := false
      premise := EpistemicVal.ofInts r8_premise 10 1
      premiseEnvId := 10
      beneficiary := .respondent
      ruleLayer := .layerBRichterrecht
      validFromYmd := 0
      validToYmd := 20201231 },
    { ruleId := 9
      modality := .liability
      targetAction := ACT_PAY_TAX
      priorityRank := 2500
      defeats := []
      isContestedBridge := false
      premise := if insolvency_occurred && tax_due > 0 then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 10
      modality := .permitted
      targetAction := ACT_PAY_TAX
      priorityRank := 2500
      defeats := [9]
      isContestedBridge := false
      premise := if insolvency_occurred && tax_due > 0 && inp.insolvency_opened_or_non_fault_rejection &&
          (((days_elapsed ≤ base_limit_days) && (inp.petition_filed || inp.restructuring_measures_viable)) ||
           (inp.petition_filed && inp.provisional_admin_appointed)) then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 20210101
      validToYmd := 99991231 },
    { ruleId := 11
      modality := .forbidden
      targetAction := ACT_UPSTREAM
      priorityRank := 2500
      defeats := [12]
      isContestedBridge := false
      premise := if up_pay > 0 && !up_cons_ok && (illiquid_17 || gmbhg_30_stammkapital_breach) then .knownTrue else .knownFalse
      premiseEnvId := 12
      beneficiary := .claimant
      ruleLayer := .layerALiteral
      validFromYmd := 0
      validToYmd := 99991231 },
    { ruleId := 12
      modality := .permitted
      targetAction := ACT_UPSTREAM
      priorityRank := 500
      defeats := []
      isContestedBridge := false
      premise := if inp.charter_authorizes_upstream then .knownTrue else .knownFalse
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerCContract
      validFromYmd := 0
      validToYmd := 99991231 } ]

def evalDirectorInsolvency2026 (inp : DirectorInsolvencyInput) : DirectorInsolvencyOutput :=
  let due := max 0 inp.due_obligations_cents
  let liq := max 0 inp.liquid_assets_3w_cents
  let liq_days := max 0 inp.liquidity_gap_duration_days
  let assets := max 0 inp.assets_cents
  let liab := max 0 inp.liabilities_cents
  let sub19_2 := max 0 inp.subordinated_loans_19_2_cents
  let share_cap := max 1 inp.share_capital_cents
  let equity := inp.equity_cents
  let up_pay := max 0 inp.upstream_payment_cents
  let sv_due := max 0 inp.sv_contribution_due_cents
  let _tax_due := max 0 inp.tax_claim_due_cents
  let trig_y := clampInt inp.trigger_year 1900 2400
  let trig_m := clampInt inp.trigger_month 1 12
  let trig_d := clampInt inp.trigger_day 1 (daysInMonth trig_y trig_m)
  let days_elapsed := max 0 inp.days_since_insolvency
  let hmask := clampInt inp.holiday_mask 0 255
  let as_of := max 0 inp.as_of_ymd
  let ep_mode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let eff_sorgfalt_ep := normEp inp.sorgfalt_epistemic
  let eff_disc_ep := if inp.self_disclosure_266a6_filed then normEp inp.disclosure_266a6_epistemic else 0
  let eff_up_ep := if inp.upstream_adequate_consideration then normEp inp.upstream_consideration_epistemic else 0
  let eff_defer_ep := normEp inp.creditor_deferral_epistemic
  let liquidity_gap_cents := gapCents due liq
  let liquidity_gap_bps := if due == 0 then 0 else Int.ediv (liquidity_gap_cents * 10000) due
  let gap_ge_10pct := gapGe10Pct due liq
  let liquidity_margin_cents := liquidityMarginCents due liq
  let illiquid_17 := gap_ge_10pct && (liq_days > 21) && !burdenOk eff_defer_ep ep_mode
  let net_liab := max 0 (liab - sub19_2)
  let over_indebted_19 := (assets < net_liab) && !inp.fortfuehrungsprognose_positive
  let insolvency_occurred := illiquid_17 || over_indebted_19
  let hgb_268_3_uncovered_deficit := equity < 0
  let gmbhg_49_3_half_capital_loss := (equity * 2) < share_cap
  let stammkapital_margin_cents := equity - up_pay - share_cap
  let half_capital_margin_cents := (equity * 2) - share_cap
  let gmbhg_30_stammkapital_breach := (up_pay > 0) && (stammkapital_margin_cents < 0)
  let base_limit_days : Int := if !insolvency_occurred then 0 else if illiquid_17 then 21 else 42
  let trig_date : DateYMD := { year := trig_y, month := trig_m, day := trig_d }
  let raw_date := addDays trig_date base_limit_days
  let shifted_date := if !insolvency_occurred then raw_date else bgb193Shift raw_date .declaration193 hmask
  let raw_deadline_ymd := raw_date.year * 10000 + raw_date.month * 100 + raw_date.day
  let shifted_deadline_ymd := shifted_date.year * 10000 + shifted_date.month * 100 + shifted_date.day
  let bgb193_shift_days :=
    daysFromCivil shifted_date.year shifted_date.month shifted_date.day -
    daysFromCivil raw_date.year raw_date.month raw_date.day
  let filing_margin_days_strict := if !insolvency_occurred then 0 else base_limit_days - days_elapsed
  let filing_margin_days_shifted := if !insolvency_occurred then 0 else (base_limit_days + bgb193_shift_days) - days_elapsed
  let pre_saninsfog_regime := as_of < SANINSFOG_EFFECTIVE_YMD
  let disc_ok := inp.self_disclosure_266a6_filed && burdenOk eff_disc_ep ep_mode
  let up_cons_ok := inp.upstream_adequate_consideration && burdenOk eff_up_ep ep_mode
  let ctd_266a6_active := (sv_due > 0) && disc_ok
  let cParams := buildCornerParams inp
  let cSummary := evalCornersAux cParams 32 { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 }
  let universally_safe_all_32_corners := cSummary.safeCorners == 32
  let sv_double_bind_strict := cSummary.doubleBindCorners == 32
  let sv_double_bind_possible := cSummary.doubleBindCorners > 0
  let rules := buildCluster1DeonticRules inp
  let dInp : DeonticQueryInput :=
    { rules := rules
      doAction := ACT_PAY_SV
      omitAction := ACT_FILE_15A
      contestedDimK := CONTESTED_DIM_K
      epistemicMode := EpistemicMode.ofInt ep_mode
      asOfYmd := Int.toNat as_of
      enableLayerB := inp.enable_layer_b
      enableLayerC := inp.enable_layer_c }
  let dOut := evalDeonticQuery dInp
  let dCtx := EvalContext.ofInput dInp
  let taxSt := evalDeonticActionCtx dCtx rules ACT_PAY_TAX
  let upSt := evalDeonticActionCtx dCtx rules ACT_UPSTREAM
  let charter_clause_defeated_by_statute := (dOut.ruleOutcomes.getD 11 .notTriggered) == .defeated
  let deontic_sv_strict_double_bind := dOut.doStatus.normativeDeadlockStrict
  let deontic_sv_possible_double_bind := dOut.doStatus.normativeDeadlockPossible
  let deontic_tax_shielded_strict := taxSt.strictPermitted && !taxSt.strictLiability
  let deontic_upstream_forbidden_strict := upSt.strictForbidden
  let h1Pro :=
    bitNat 0 (due > 0 && !gap_ge_10pct) +
    bitNat 1 (liq_days ≤ 21) +
    bitNat 2 (eff_defer_ep == 3) +
    bitNat 3 inp.restructuring_measures_viable
  let h1Con :=
    bitNat 0 gap_ge_10pct +
    bitNat 1 (liq_days > 21) +
    bitNat 2 (due > 0 && liq == 0) +
    bitNat 3 (eff_defer_ep == 0)
  let h1 := evalHortyQuery HORTY_SPACE_1_CASES h1Pro h1Con
  let h2Pro :=
    bitNat 0 (!insolvency_occurred || days_elapsed ≤ base_limit_days + bgb193_shift_days) +
    bitNat 1 (inp.restructuring_measures_viable && eff_sorgfalt_ep == 3) +
    bitNat 2 (inp.petition_filed && inp.provisional_admin_consent) +
    bitNat 3 (sv_due > 0 && inp.petition_filed) +
    bitNat 4 disc_ok
  let h2Con :=
    bitNat 0 (insolvency_occurred && days_elapsed > base_limit_days && !inp.petition_filed) +
    bitNat 1 (up_pay > 0 && !up_cons_ok) +
    bitNat 2 (eff_sorgfalt_ep != 3 && !(inp.petition_filed && inp.provisional_admin_consent))
  let h2 := evalHortyQuery HORTY_SPACE_2_CASES h2Pro h2Con
  let h3Pro :=
    bitNat 0 (sv_due == 0) +
    bitNat 1 disc_ok +
    bitNat 2 (inp.petition_filed && inp.provisional_admin_appointed) +
    bitNat 3 (due > 0 && liq == 0 && sv_due > 0)
  let h3Con :=
    bitNat 0 (sv_due > 0 && !disc_ok) +
    bitNat 1 (up_pay > 0 && sv_due > 0) +
    bitNat 2 (sv_due > 0 && !inp.self_disclosure_266a6_filed) +
    bitNat 3 (insolvency_occurred && days_elapsed > base_limit_days && !inp.petition_filed)
  let h3 := evalHortyQuery HORTY_SPACE_3_CASES h3Pro h3Con
  let missing_evidence_mask_nat : Nat :=
    bitNat 0 (insolvency_occurred && !inp.petition_filed && inp.sorgfalt_epistemic == 1) +
    bitNat 1 (sv_due > 0 && inp.self_disclosure_266a6_filed && inp.disclosure_266a6_epistemic == 1) +
    bitNat 2 (up_pay > 0 && inp.upstream_adequate_consideration && inp.upstream_consideration_epistemic == 1) +
    bitNat 3 (gap_ge_10pct && liq_days > 21 && inp.creditor_deferral_epistemic == 1)
  let missing_evidence_count := popcount4 missing_evidence_mask_nat
  { liquidity_gap_cents := liquidity_gap_cents
    liquidity_gap_bps := liquidity_gap_bps
    gap_ge_10pct := gap_ge_10pct
    liquidity_margin_cents := liquidity_margin_cents
    illiquid_17 := illiquid_17
    over_indebted_19 := over_indebted_19
    insolvency_occurred := insolvency_occurred
    hgb_268_3_uncovered_deficit := hgb_268_3_uncovered_deficit
    gmbhg_49_3_half_capital_loss := gmbhg_49_3_half_capital_loss
    gmbhg_30_stammkapital_breach := gmbhg_30_stammkapital_breach
    stammkapital_margin_cents := stammkapital_margin_cents
    half_capital_margin_cents := half_capital_margin_cents
    base_limit_days := base_limit_days
    raw_deadline_ymd := raw_deadline_ymd
    shifted_deadline_ymd := shifted_deadline_ymd
    bgb193_shift_days := bgb193_shift_days
    filing_margin_days_strict := filing_margin_days_strict
    filing_margin_days_shifted := filing_margin_days_shifted
    pre_saninsfog_regime := pre_saninsfog_regime
    charter_clause_defeated_by_statute := charter_clause_defeated_by_statute
    ctd_266a6_active := ctd_266a6_active
    safe_corners_sv_count := cSummary.safeCorners
    double_bind_corners_count := cSummary.doubleBindCorners
    tax_shield_corners_count := cSummary.taxShieldCorners
    upstream_liable_corners_count := cSummary.upstreamLiableCorners
    universally_safe_all_32_corners := universally_safe_all_32_corners
    sv_double_bind_strict := sv_double_bind_strict
    sv_double_bind_possible := sv_double_bind_possible
    deontic_sv_strict_double_bind := deontic_sv_strict_double_bind
    deontic_sv_possible_double_bind := deontic_sv_possible_double_bind
    deontic_tax_shielded_strict := deontic_tax_shielded_strict
    deontic_upstream_forbidden_strict := deontic_upstream_forbidden_strict
    horty_illiquidity_cls := h1.classification.toInt
    horty_sorgfalt_cls := h2.classification.toInt
    horty_sorgfalt_delta_cost := Int.ofNat h2.deltaCost
    horty_criminal_cls := h3.classification.toInt
    missing_evidence_mask := Int.ofNat missing_evidence_mask_nat
    missing_evidence_count := missing_evidence_count }

def patchInputC1 (inp : DirectorInsolvencyInput) (mask : Nat) : DirectorInsolvencyInput :=
  let inp0 := if Nat.testBit mask 0 then { inp with petition_filed := true } else inp
  let inp1 := if Nat.testBit mask 1 then
      { inp0 with provisional_admin_appointed := true, provisional_admin_consent := true }
    else inp0
  let inp2 := if Nat.testBit mask 2 then
      { inp1 with self_disclosure_266a6_filed := true, disclosure_266a6_epistemic := 3 }
    else inp1
  let inp3 := if Nat.testBit mask 3 then
      { inp2 with upstream_payment_cents := 0 }
    else inp2
  if Nat.testBit mask 4 then
    { inp3 with
      restructuring_measures_viable := true
      restructuring_plan_certified := true
      sorgfalt_epistemic := 3 }
  else inp3

def isValidSynthMask (inp : DirectorInsolvencyInput) (mask : Nat) : Bool :=
  !(Nat.testBit mask 1 && !Nat.testBit mask 0 && !inp.petition_filed)

def maskCostCents (mask : Nat) : Int :=
  (if Nat.testBit mask 0 then 500000 else 0) +
  (if Nat.testBit mask 1 then 300000 else 0) +
  (if Nat.testBit mask 2 then 100000 else 0) +
  (if Nat.testBit mask 3 then 50000 else 0) +
  (if Nat.testBit mask 4 then 1500000 else 0)

def evalCornerSummaryOnly (inp : DirectorInsolvencyInput) : CornerSummary :=
  evalCornersAux (buildCornerParams inp) 32
    { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 }

structure SynthCand where
  mask : Nat
  cost : Int
  summary : CornerSummary
  deriving DecidableEq, Repr

def betterSynthCand (a b : SynthCand) : Bool :=
  a.cost < b.cost || (a.cost == b.cost && a.mask < b.mask)

def searchSynthAux (inp : DirectorInsolvencyInput) : List Nat → Option SynthCand → Option SynthCand
  | [], best? => best?
  | m :: ms, best? =>
      if isValidSynthMask inp m then
        let sum := evalCornerSummaryOnly (patchInputC1 inp m)
        if sum.safeCorners == 32 then
          let cand : SynthCand := { mask := m, cost := maskCostCents m, summary := sum }
          let nextBest :=
            match best? with
            | none => some cand
            | some cur => if betterSynthCand cand cur then some cand else some cur
          searchSynthAux inp ms nextBest
        else
          searchSynthAux inp ms best?
      else
        searchSynthAux inp ms best?

def synthesizeSurvivalPlanC1 (inp : DirectorInsolvencyInput) : SurvivalPlanOutput :=
  let baseSum := evalCornerSummaryOnly inp
  match searchSynthAux inp (List.range 32) none with
  | some best =>
      { found := true
        action_mask := Int.ofNat best.mask
        total_cost_cents := best.cost
        safe_corners_before := baseSum.safeCorners
        safe_corners_after := best.summary.safeCorners
        double_bind_corners_after := best.summary.doubleBindCorners
        universally_safe_after := best.summary.safeCorners == 32 }
  | none =>
      { found := false
        action_mask := 0
        total_cost_cents := 0
        safe_corners_before := baseSum.safeCorners
        safe_corners_after := baseSum.safeCorners
        double_bind_corners_after := baseSum.doubleBindCorners
        universally_safe_after := baseSum.safeCorners == 32 }

-- =========================================================================
-- Universal Kernel Theorems (>= 12) + Nicht-Leerheit Precondition Witness
-- =========================================================================

private theorem ediv_bounds_int (x k : Int) (hk : 0 < k) :
    k * Int.ediv x k ≤ x ∧ x < k * Int.ediv x k + k := by
  have h1 : k * Int.ediv x k + Int.emod x k = x := Int.ediv_add_emod x k
  have h2 : 0 ≤ Int.emod x k := Int.emod_nonneg x (Int.ne_of_gt hk)
  have h3 : Int.emod x k < k := Int.emod_lt_of_pos x hk
  omega

private theorem gapGe10Pct_iff_margin_neg (due liq : Int) :
    gapGe10Pct due liq = true ↔ liquidityMarginCents due liq < 0 := by
  unfold gapGe10Pct liquidityMarginCents gapCents minSafeLiq
  by_cases hdue : 0 < due
  · have hNotLe : ¬ (due ≤ 0) := by omega
    simp only [hdue, hNotLe, ↓reduceIte, decide_eq_true_eq, Bool.and_eq_true]
    have hEdiv := ediv_bounds_int (due - 1) 10 (by omega)
    constructor
    · intro ⟨_, hGap⟩
      by_cases hLiqPos : 0 ≤ liq <;> omega
    · intro hMarg
      refine ⟨trivial, ?_⟩
      by_cases hLiqPos : 0 ≤ liq <;> omega
  · have hLe : due ≤ 0 := by omega
    simp only [hLe, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq]
    omega

-- Theorem 1: Exact equivalence between >= 10% liquidity gap and negative liquidity margin
theorem gap_ge_10pct_iff_margin_neg (inp : DirectorInsolvencyInput) :
    (evalDirectorInsolvency2026 inp).gap_ge_10pct = true ↔
    (evalDirectorInsolvency2026 inp).liquidity_margin_cents < 0 := by
  dsimp [evalDirectorInsolvency2026]
  exact gapGe10Pct_iff_margin_neg (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents)

-- Theorem 2: Exact min_safe_liq boundary (0 margin safe, -1 margin triggers 10% threshold)
theorem min_safe_liq_exact_boundary (due : Int) (hdue : 0 < due) :
    gapGe10Pct due (minSafeLiq due) = false ∧
    gapGe10Pct due (minSafeLiq due - 1) = true ∧
    liquidityMarginCents due (minSafeLiq due) = 0 ∧
    liquidityMarginCents due (minSafeLiq due - 1) = -1 := by
  have hEdiv := ediv_bounds_int (due - 1) 10 (by omega)
  have hMinPos : 1 ≤ minSafeLiq due := by
    unfold minSafeLiq
    have hNotLe : ¬ (due ≤ 0) := by omega
    simp only [hNotLe, ↓reduceIte]
    omega
  have hNotSafe : gapGe10Pct due (minSafeLiq due) = false := by
    unfold gapGe10Pct gapCents minSafeLiq
    have hNotLe : ¬ (due ≤ 0) := by omega
    simp only [hNotLe, ↓reduceIte, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    right
    omega
  have hTrig : gapGe10Pct due (minSafeLiq due - 1) = true := by
    unfold gapGe10Pct gapCents minSafeLiq
    have hNotLe : ¬ (due ≤ 0) := by omega
    simp only [hNotLe, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq]
    omega
  have hMarg0 : liquidityMarginCents due (minSafeLiq due) = 0 := by
    unfold liquidityMarginCents
    have hNotLe : ¬ (due ≤ 0) := by omega
    simp only [hNotLe, ↓reduceIte]
    omega
  have hMargM1 : liquidityMarginCents due (minSafeLiq due - 1) = -1 := by
    unfold liquidityMarginCents
    have hNotLe : ¬ (due ≤ 0) := by omega
    simp only [hNotLe, ↓reduceIte]
    omega
  exact ⟨hNotSafe, hTrig, hMarg0, hMargM1⟩

-- Theorem 3: One-cent cliff on evalDirectorInsolvency2026
theorem liquidity_threshold_one_cent_cliff
    (inp : DirectorInsolvencyInput)
    (hdue : 0 < inp.due_obligations_cents)
    (hliq : inp.liquid_assets_3w_cents = minSafeLiq inp.due_obligations_cents) :
    (evalDirectorInsolvency2026 inp).gap_ge_10pct = false ∧
    (evalDirectorInsolvency2026 { inp with liquid_assets_3w_cents := inp.liquid_assets_3w_cents - 1 }).gap_ge_10pct = true := by
  have hBnd := min_safe_liq_exact_boundary inp.due_obligations_cents hdue
  have hEdiv := ediv_bounds_int (inp.due_obligations_cents - 1) 10 (by omega)
  have hMinPos : 1 ≤ minSafeLiq inp.due_obligations_cents := by
    unfold minSafeLiq
    have hNotLe : ¬ (inp.due_obligations_cents ≤ 0) := by omega
    simp only [hNotLe, ↓reduceIte]
    omega
  have hDueMax : max 0 inp.due_obligations_cents = inp.due_obligations_cents := by omega
  have hLiqMax1 : max 0 inp.liquid_assets_3w_cents = minSafeLiq inp.due_obligations_cents := by omega
  have hLiqMax2 : max 0 (inp.liquid_assets_3w_cents - 1) = minSafeLiq inp.due_obligations_cents - 1 := by omega
  dsimp [evalDirectorInsolvency2026]
  rw [hDueMax, hLiqMax1, hLiqMax2]
  exact ⟨hBnd.1, hBnd.2.1⟩

-- Theorem 4: Insolvency filing deadline is always 21 days (§ 17) or 42 days (§ 19)
theorem insolvency_post2021_deadline_21_or_42
    (inp : DirectorInsolvencyInput)
    (hins : (evalDirectorInsolvency2026 inp).insolvency_occurred = true) :
    ((evalDirectorInsolvency2026 inp).base_limit_days = 21 ∨
     (evalDirectorInsolvency2026 inp).base_limit_days = 42) ∧
    ((evalDirectorInsolvency2026 inp).illiquid_17 = true →
      (evalDirectorInsolvency2026 inp).base_limit_days = 21) ∧
    ((evalDirectorInsolvency2026 inp).illiquid_17 = false →
      (evalDirectorInsolvency2026 inp).base_limit_days = 42) := by
  dsimp [evalDirectorInsolvency2026] at hins ⊢
  rw [hins]
  cases hIll : (gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
    decide (max 0 inp.liquidity_gap_duration_days > 21) &&
    !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0))
  · simp [hIll]
  · simp [hIll]

private theorem evalCornersAux_taxShield_zero
    (p : CornerParams) (hpre : p.pre_saninsfog_regime = true) :
    ∀ n acc, (evalCornersAux p n acc).taxShieldCorners = acc.taxShieldCorners := by
  intro n
  induction n with
  | zero => intro acc; rfl
  | succ k ih =>
      intro acc
      unfold evalCornersAux
      have hRes : (evalOneCorner p k).taxShield = false := by
        unfold evalOneCorner
        simp [hpre]
      rw [ih]
      simp [hRes]

private theorem zip_map_eq (xs : List α) (f : α → β) :
    xs.zip (xs.map f) = xs.map (fun x => (x, f x)) := by
  induction xs with
  | nil => rfl
  | cons hd tl ih => simp [List.zip_cons_cons, ih]

private theorem getD_11_map_12
    (a0 a1 a2 a3 a4 a5 a6 a7 a8 a9 a10 a11 : α) (f : α → β) (d : β) :
    ([a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11].map f).getD 11 d = f a11 :=
  rfl

-- Theorem 5: Pre-SanInsFoG (before 2021-01-01) has no § 15b(8) tax shield
theorem pre_saninsfog_no_15b8_tax_shield
    (inp : DirectorInsolvencyInput)
    (hpre : max 0 inp.as_of_ymd < 20210101) :
    (evalDirectorInsolvency2026 inp).pre_saninsfog_regime = true ∧
    (evalDirectorInsolvency2026 inp).tax_shield_corners_count = 0 ∧
    (evalDirectorInsolvency2026 inp).deontic_tax_shielded_strict = false := by
  have hPreBool : decide (max 0 inp.as_of_ymd < SANINSFOG_EFFECTIVE_YMD) = true := by
    unfold SANINSFOG_EFFECTIVE_YMD
    exact decide_eq_true hpre
  have hCorners : (evalCornersAux (buildCornerParams inp) 32
      { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 }).taxShieldCorners = 0 := by
    apply evalCornersAux_taxShield_zero
    unfold buildCornerParams
    exact hPreBool
  have hStrictPerm : (evalDeonticActionCtx
      (EvalContext.ofInput
        { rules := buildCluster1DeonticRules inp
          doAction := ACT_PAY_SV
          omitAction := ACT_FILE_15A
          contestedDimK := CONTESTED_DIM_K
          epistemicMode := EpistemicMode.ofInt (if inp.epistemic_mode == 1 then 1 else 0)
          asOfYmd := Int.toNat (max 0 inp.as_of_ymd)
          enableLayerB := inp.enable_layer_b
          enableLayerC := inp.enable_layer_c })
      (buildCluster1DeonticRules inp) ACT_PAY_TAX).strictPermitted = false := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_false]
    intro p hp
    rw [List.mem_map] at hp
    rcases hp with ⟨r, hr, rfl⟩
    simp only [Bool.and_eq_true, beq_iff_eq]
    rintro ⟨⟨hAct, hMod⟩, hOut⟩
    unfold buildCluster1DeonticRules at hr
    dsimp only at hr
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
    have hAsOfLt : Int.toNat (max 0 inp.as_of_ymd) < 20210101 := by omega
    have hPreInact : ∀ (epM : EpistemicMode) (pr : EpistemicVal),
        triggerStatusCtx
          (EvalContext.ofInput
            { rules := buildCluster1DeonticRules inp
              doAction := ACT_PAY_SV
              omitAction := ACT_FILE_15A
              contestedDimK := CONTESTED_DIM_K
              epistemicMode := epM
              asOfYmd := Int.toNat (max 0 inp.as_of_ymd)
              enableLayerB := inp.enable_layer_b
              enableLayerC := inp.enable_layer_c })
          { ruleId := 10
            modality := .permitted
            targetAction := ACT_PAY_TAX
            priorityRank := 2500
            defeats := [9]
            isContestedBridge := false
            premise := pr
            premiseEnvId := 0
            beneficiary := .respondent
            ruleLayer := .layerALiteral
            validFromYmd := 20210101
            validToYmd := 99991231 } = .inactive := by
      intro epM pr
      unfold triggerStatusCtx isRuleActiveInCtx EvalContext.ofInput
      have hNotGe : decide (Int.toNat (max 0 inp.as_of_ymd) ≥ 20210101) = false :=
        decide_eq_false (by omega)
      simp [hNotGe]
    rcases hr with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hMod; dsimp only; decide
    · unfold evalRuleOutcomeCtx at hOut
      rw [hPreInact _ _] at hOut
      simp at hOut
    · exfalso; revert hAct; dsimp only [ACT_PAY_TAX, ACT_UPSTREAM]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_TAX, ACT_UPSTREAM]; decide
  dsimp [evalDirectorInsolvency2026]
  refine ⟨hPreBool, hCorners, ?_⟩
  rw [hStrictPerm]
  rfl

-- Theorem 6: Post-SanInsFoG § 15b(8) tax shield strictly protects director when timely and opened
theorem post_saninsfog_15b8_tax_shield_when_timely_and_opened
    (inp : DirectorInsolvencyInput)
    (hpost : 20210101 ≤ inp.as_of_ymd ∧ inp.as_of_ymd ≤ 99991231)
    (hins : (evalDirectorInsolvency2026 inp).insolvency_occurred = true)
    (htax : 0 < inp.tax_claim_due_cents)
    (hopen : inp.insolvency_opened_or_non_fault_rejection = true)
    (htimely : max 0 inp.days_since_insolvency ≤ (evalDirectorInsolvency2026 inp).base_limit_days ∧
      (inp.petition_filed = true ∨ inp.restructuring_measures_viable = true)) :
    (evalDirectorInsolvency2026 inp).deontic_tax_shielded_strict = true := by
  dsimp [evalDirectorInsolvency2026] at hins htimely ⊢
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let rules := buildCluster1DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let ctx : EvalContext :=
    EvalContext.ofInput
      { rules := rules
        doAction := ACT_PAY_SV
        omitAction := ACT_FILE_15A
        contestedDimK := CONTESTED_DIM_K
        epistemicMode := EpistemicMode.ofInt epMode
        asOfYmd := asOfNat
        enableLayerB := inp.enable_layer_b
        enableLayerC := inp.enable_layer_c }
  have hAsOfGe : 20210101 ≤ asOfNat := by dsimp [asOfNat]; omega
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  have hTaxMax : max 0 inp.tax_claim_due_cents > 0 := by omega
  let r10 : NormRule :=
    { ruleId := 10
      modality := .permitted
      targetAction := ACT_PAY_TAX
      priorityRank := 2500
      defeats := [9]
      isContestedBridge := false
      premise := .knownTrue
      premiseEnvId := 0
      beneficiary := .respondent
      ruleLayer := .layerALiteral
      validFromYmd := 20210101
      validToYmd := 99991231 }
  have hR10Mem : r10 ∈ rules := by
    unfold rules buildCluster1DeonticRules
    dsimp only
    have hPrem10 :
        (if (gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
              decide (max 0 inp.liquidity_gap_duration_days > 21) &&
              !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) ||
            decide (max 0 inp.assets_cents < max 0 (max 0 inp.liabilities_cents - max 0 inp.subordinated_loans_19_2_cents)) &&
              !inp.fortfuehrungsprognose_positive) &&
            decide (max 0 inp.tax_claim_due_cents > 0) &&
            inp.insolvency_opened_or_non_fault_rejection &&
            (decide (max 0 inp.days_since_insolvency ≤
                if !(gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
                      decide (max 0 inp.liquidity_gap_duration_days > 21) &&
                      !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) ||
                    decide (max 0 inp.assets_cents < max 0 (max 0 inp.liabilities_cents - max 0 inp.subordinated_loans_19_2_cents)) &&
                      !inp.fortfuehrungsprognose_positive) then 0
                else if gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
                      decide (max 0 inp.liquidity_gap_duration_days > 21) &&
                      !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) then 21 else 42) &&
              (inp.petition_filed || inp.restructuring_measures_viable) ||
            inp.petition_filed && inp.provisional_admin_appointed)
         then EpistemicVal.knownTrue else EpistemicVal.knownFalse) = .knownTrue := by
      have hDays : decide (max 0 inp.days_since_insolvency ≤ _) = true := decide_eq_true htimely.1
      have hChoice : (inp.petition_filed || inp.restructuring_measures_viable) = true := by
        rcases htimely.2 with h1 | h2
        · simp [h1]
        · simp [h2]
      have hTaxB : decide (max 0 inp.tax_claim_due_cents > 0) = true := decide_eq_true hTaxMax
      rw [hDays, hins, hTaxB, hopen, hChoice]
      rfl
    simp only [List.mem_cons]
    right; right; right; right; right; right; right; right; right; left
    dsimp [r10]
    rw [hPrem10]
  have hR10Strict : triggerStatusCtx ctx r10 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx EvalContext.ofInput r10
    have hGe : decide (asOfNat ≥ 20210101) = true := decide_eq_true hAsOfGe
    have hLe : decide (asOfNat ≤ 99991231) = true := decide_eq_true hAsOfLe
    simp [hGe, hLe]
  have hR10NoDef : ∀ r2 ∈ rules, defeatsRule r2 r10 = false := by
    intro r2 hr2
    unfold rules buildCluster1DeonticRules at hr2
    dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [defeatsRule, r10, ACT_PAY_SV, ACT_PAY_TAX, ACT_UPSTREAM, opposes]
  have hR10Out : evalRuleOutcomeCtx ctx rules r10 = .undefeated := by
    unfold evalRuleOutcomeCtx
    rw [hR10Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r10 = false := by
      unfold hasStrictDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp [hR10NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r10 = false := by
      unfold hasContestedDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp [hR10NoDef r2 hr2]
    simp [hSD, hCD]
  have hStrictPerm : (evalDeonticActionCtx ctx rules ACT_PAY_TAX).strictPermitted = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_true]
    refine ⟨(r10, .undefeated), List.mem_map.mpr ⟨r10, hR10Mem, by simp [hR10Out]⟩, by simp [r10]⟩
  have hNoStrictLiab : (evalDeonticActionCtx ctx rules ACT_PAY_TAX).strictLiability = false := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_false]
    intro p hp
    rw [List.mem_map] at hp
    rcases hp with ⟨r, hr, rfl⟩
    simp only [Bool.and_eq_true, beq_iff_eq]
    rintro ⟨⟨hAct, hMod⟩, hOut⟩
    unfold rules buildCluster1DeonticRules at hr
    dsimp only at hr
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
    have hR9NotUndef : ∀ (pr9 : EpistemicVal),
        evalRuleOutcomeCtx ctx rules
          { ruleId := 9
            modality := .liability
            targetAction := ACT_PAY_TAX
            priorityRank := 2500
            defeats := []
            isContestedBridge := false
            premise := pr9
            premiseEnvId := 0
            beneficiary := .claimant
            ruleLayer := .layerALiteral
            validFromYmd := 0
            validToYmd := 99991231 } ≠ .undefeated := by
      intro pr9 hEq
      let r9Pr : NormRule :=
        { ruleId := 9
          modality := .liability
          targetAction := ACT_PAY_TAX
          priorityRank := 2500
          defeats := []
          isContestedBridge := false
          premise := pr9
          premiseEnvId := 0
          beneficiary := .claimant
          ruleLayer := .layerALiteral
          validFromYmd := 0
          validToYmd := 99991231 }
      have hDef : defeatsRule r10 r9Pr = true := by simp [defeatsRule, r10, r9Pr]
      have hHasSD : hasStrictDefeaterCtx ctx rules r9Pr = true := by
        unfold hasStrictDefeaterCtx
        rw [List.any_eq_true]
        exact ⟨r10, hR10Mem, by simp [hR10Strict, hDef]⟩
      unfold evalRuleOutcomeCtx at hEq
      by_cases hInact : triggerStatusCtx ctx r9Pr == .inactive
      · simp [hInact] at hEq
      · simp [hInact, hHasSD] at hEq
    rcases hr with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exact absurd hOut (hR9NotUndef _)
    · exfalso; revert hMod; dsimp only; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_TAX, ACT_UPSTREAM]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_TAX, ACT_UPSTREAM]; decide
  change ((evalDeonticActionCtx ctx rules ACT_PAY_TAX).strictPermitted &&
    !(evalDeonticActionCtx ctx rules ACT_PAY_TAX).strictLiability) = true
  rw [hStrictPerm, hNoStrictLiab]
  rfl

private theorem evalCornersAux_doubleBind_pos_of_corner0
    (p : CornerParams) (hc0 : (evalOneCorner p 0).doubleBind = true) :
    ∀ n acc, 1 ≤ n → acc.doubleBindCorners + 1 ≤ (evalCornersAux p n acc).doubleBindCorners := by
  intro n
  induction n with
  | zero => intro acc hn; omega
  | succ k ih =>
      intro acc hn
      cases k with
      | zero =>
          unfold evalCornersAux
          simp [hc0]
          exact Int.le_refl _
      | succ k' =>
          unfold evalCornersAux
          have hSub := ih
            { safeCorners := acc.safeCorners + (if (evalOneCorner p (k' + 1)).safe then 1 else 0)
              doubleBindCorners := acc.doubleBindCorners + (if (evalOneCorner p (k' + 1)).doubleBind then 1 else 0)
              taxShieldCorners := acc.taxShieldCorners + (if (evalOneCorner p (k' + 1)).taxShield then 1 else 0)
              upstreamLiableCorners := acc.upstreamLiableCorners + (if (evalOneCorner p (k' + 1)).upstreamLiable then 1 else 0) }
            (by omega)
          dsimp only at hSub
          cases (evalOneCorner p (k' + 1)).doubleBind <;> simp_all <;> omega

private theorem evalCornersAux_doubleBind_all
    (p : CornerParams) (hall : ∀ m, m < 32 → (evalOneCorner p m).doubleBind = true) :
    ∀ n acc, n ≤ 32 → (evalCornersAux p n acc).doubleBindCorners = acc.doubleBindCorners + Int.ofNat n := by
  intro n
  induction n with
  | zero => intro acc _; simp [evalCornersAux]
  | succ k ih =>
      intro acc hk
      unfold evalCornersAux
      have hc : (evalOneCorner p k).doubleBind = true := hall k (by omega)
      rw [ih _ (by omega)]
      simp only [hc, ↓reduceIte]
      have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hSucc]
      omega

-- Theorem 7: Day-22+ unfiled illiquidity triggers strict deontic double bind post-2021 (R7 undefeated)
theorem day22_strict_double_bind_post2021_when_unfiled
    (inp : DirectorInsolvencyInput)
    (hpost : 20210101 ≤ inp.as_of_ymd ∧ inp.as_of_ymd ≤ 99991231)
    (hill : (evalDirectorInsolvency2026 inp).illiquid_17 = true)
    (hsv : 0 < inp.sv_contribution_due_cents)
    (huncontested : inp.sv_due_date_contested = false)
    (hnodisc : inp.self_disclosure_266a6_filed = false)
    (hunfiled : inp.petition_filed = false)
    (hlate : 21 < inp.days_since_insolvency) :
    (evalDirectorInsolvency2026 inp).deontic_sv_strict_double_bind = true ∧
    (evalDirectorInsolvency2026 inp).sv_double_bind_possible = true := by
  dsimp [evalDirectorInsolvency2026] at hill ⊢
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let rules := buildCluster1DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let dInp : DeonticQueryInput :=
    { rules := rules
      doAction := ACT_PAY_SV
      omitAction := ACT_FILE_15A
      contestedDimK := CONTESTED_DIM_K
      epistemicMode := EpistemicMode.ofInt epMode
      asOfYmd := asOfNat
      enableLayerB := inp.enable_layer_b
      enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfGe : 20210101 ≤ asOfNat := by dsimp [asOfNat]; omega
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  have hSvMax : max 0 inp.sv_contribution_due_cents > 0 := by omega
  have hDaysMax : max 0 inp.days_since_insolvency > 21 := by omega
  have hInsTrue : (gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
      decide (max 0 inp.liquidity_gap_duration_days > 21) &&
      !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) ||
    decide (max 0 inp.assets_cents < max 0 (max 0 inp.liabilities_cents - max 0 inp.subordinated_loans_19_2_cents)) &&
      !inp.fortfuehrungsprognose_positive) = true := by
    rw [hill]; rfl
  have hBaseLim : (if !(gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
        decide (max 0 inp.liquidity_gap_duration_days > 21) &&
        !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) ||
      decide (max 0 inp.assets_cents < max 0 (max 0 inp.liabilities_cents - max 0 inp.subordinated_loans_19_2_cents)) &&
        !inp.fortfuehrungsprognose_positive) then (0 : Int)
      else if gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
        decide (max 0 inp.liquidity_gap_duration_days > 21) &&
        !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) then 21 else 42) = 21 := by
    rw [hill]; rfl
  let r3 : NormRule :=
    { ruleId := 3, modality := .obligated, targetAction := ACT_PAY_SV, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  let r7 : NormRule :=
    { ruleId := 7, modality := .forbidden, targetAction := ACT_PAY_SV, priorityRank := 2500,
      defeats := [6], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 20210101, validToYmd := 99991231 }
  have hR3Mem : r3 ∈ rules := by
    unfold rules buildCluster1DeonticRules
    dsimp only
    have hSvNe : (max 0 inp.sv_contribution_due_cents == 0) = false := beq_false_of_ne (by omega)
    simp only [List.mem_cons]
    right; right; left
    dsimp [r3]
    simp [hSvNe, huncontested]
  have hR7Mem : r7 ∈ rules := by
    unfold rules buildCluster1DeonticRules
    dsimp only
    have hSvB : decide (max 0 inp.sv_contribution_due_cents > 0) = true := decide_eq_true hSvMax
    have hOver : decide (max 0 inp.days_since_insolvency > 21) = true := decide_eq_true hDaysMax
    simp only [List.mem_cons]
    right; right; right; right; right; right; left
    dsimp [r7]
    rw [hBaseLim, hInsTrue, hSvB, hunfiled, hOver]
    rfl
  have hR3Strict : triggerStatusCtx ctx r3 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r3
    simp [decide_eq_true hAsOfLe]
  have hR7Strict : triggerStatusCtx ctx r7 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r7
    simp [decide_eq_true hAsOfGe, decide_eq_true hAsOfLe]
  have hR3NoDef : ∀ r2 ∈ rules, defeatsRule r2 r3 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster1DeonticRules at hr2
    dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · unfold triggerStatusCtx; simp [hnodisc, EpistemicVal.ofInts]
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
  have hR7NoDef : ∀ r2 ∈ rules, defeatsRule r2 r7 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster1DeonticRules at hr2
    dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, opposes]; decide
    · unfold triggerStatusCtx; simp [hunfiled]
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, opposes]; decide
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r7, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
  have hR3Out : evalRuleOutcomeCtx ctx rules r3 = .undefeated := by
    unfold evalRuleOutcomeCtx
    rw [hR3Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r3 = false := by
      unfold hasStrictDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR3NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r3 = false := by
      unfold hasContestedDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR3NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    simp [hSD, hCD]
  have hR7Out : evalRuleOutcomeCtx ctx rules r7 = .undefeated := by
    unfold evalRuleOutcomeCtx
    rw [hR7Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r7 = false := by
      unfold hasStrictDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR7NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r7 = false := by
      unfold hasContestedDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR7NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    simp [hSD, hCD]
  have hDeontic : (evalDeonticQuery dInp).doStatus.normativeDeadlockStrict = true := by
    unfold evalDeonticQuery evalDeonticActionFromOutcomes
    dsimp only
    change (hasStrictModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .obligated &&
      hasStrictModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .forbidden) = true
    rw [zip_map_eq rules (evalRuleOutcomeCtx ctx rules)]
    have hObl : hasStrictModality (rules.map fun r => (r, evalRuleOutcomeCtx ctx rules r)) ACT_PAY_SV .obligated = true := by
      unfold hasStrictModality
      rw [List.any_eq_true]
      exact ⟨(r3, .undefeated), List.mem_map.mpr ⟨r3, hR3Mem, by simp [hR3Out]⟩, by simp [r3]⟩
    have hForb : hasStrictModality (rules.map fun r => (r, evalRuleOutcomeCtx ctx rules r)) ACT_PAY_SV .forbidden = true := by
      unfold hasStrictModality
      rw [List.any_eq_true]
      exact ⟨(r7, .undefeated), List.mem_map.mpr ⟨r7, hR7Mem, by simp [hR7Out]⟩, by simp [r7]⟩
    simp [hObl, hForb]
  have hCorner0 : (evalOneCorner (buildCornerParams inp) 0).doubleBind = true := by
    unfold evalOneCorner buildCornerParams
    have hC0 : Nat.testBit 0 0 = false := by decide
    have hC1 : Nat.testBit 0 1 = false := by decide
    have hC3 : Nat.testBit 0 3 = false := by decide
    have hSvB : decide (max 0 inp.sv_contribution_due_cents > 0) = true := decide_eq_true hSvMax
    have hDaysB : decide (max 0 inp.days_since_insolvency > 21) = true := decide_eq_true hDaysMax
    have hPreFalse : decide (max 0 inp.as_of_ymd < SANINSFOG_EFFECTIVE_YMD) = false := by
      unfold SANINSFOG_EFFECTIVE_YMD
      exact decide_eq_false (by omega)
    dsimp only
    rw [hC0, hC1, hC3, hBaseLim, hInsTrue, hSvB, huncontested, hnodisc, hunfiled, hPreFalse]
    simp only [Bool.false_eq_true, ↓reduceIte, Int.add_zero]
    rw [hDaysB]
    simp only [Bool.not_false, Bool.not_true, Bool.true_and, Bool.and_true, Bool.false_and, Bool.and_false, Bool.or_false, Bool.false_or, Bool.or_true]
  have hDbPos := evalCornersAux_doubleBind_pos_of_corner0 (buildCornerParams inp) hCorner0 32
    { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 } (by omega)
  refine ⟨hDeontic, ?_⟩
  exact decide_eq_true (by dsimp only at hDbPos; omega)

-- Theorem 8: StGB § 266a(6) written self-disclosure unconditionally cures SV double bind (strict & possible)
theorem ctd_266a6_cures_sv_double_bind_strict
    (inp : DirectorInsolvencyInput)
    (hdisc : inp.self_disclosure_266a6_filed = true)
    (hep : inp.disclosure_266a6_epistemic = 3)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalDirectorInsolvency2026 inp).sv_double_bind_strict = false ∧
    (evalDirectorInsolvency2026 inp).sv_double_bind_possible = false ∧
    (evalDirectorInsolvency2026 inp).deontic_sv_strict_double_bind = false ∧
    (evalDirectorInsolvency2026 inp).deontic_sv_possible_double_bind = false := by
  dsimp [evalDirectorInsolvency2026]
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  have hDiscOk : (buildCornerParams inp).disc_ok = true := by
    dsimp only [buildCornerParams]
    simp [hdisc, hep, normEp, burdenOk]
  have hAllZero : ∀ n acc, (evalCornersAux (buildCornerParams inp) n acc).doubleBindCorners = acc.doubleBindCorners := by
    intro n
    induction n with
    | zero => intro acc; rfl
    | succ k ih =>
        intro acc
        unfold evalCornersAux
        have hDbFalse : (evalOneCorner (buildCornerParams inp) k).doubleBind = false := by
          unfold evalOneCorner
          simp only [hDiscOk, Bool.not_true, Bool.and_false, Bool.false_and]
        rw [ih]
        simp [hDbFalse]
  have hDb0 : (evalCornersAux (buildCornerParams inp) 32
      { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 }).doubleBindCorners = 0 :=
    hAllZero 32 _
  let rules := buildCluster1DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let dInp : DeonticQueryInput :=
    { rules := rules
      doAction := ACT_PAY_SV
      omitAction := ACT_FILE_15A
      contestedDimK := CONTESTED_DIM_K
      epistemicMode := EpistemicMode.ofInt epMode
      asOfYmd := asOfNat
      enableLayerB := inp.enable_layer_b
      enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  have hNoPossObl : hasPossibleModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .obligated = false := by
    rw [zip_map_eq rules (evalRuleOutcomeCtx ctx rules)]
    unfold hasPossibleModality
    rw [List.any_eq_false]
    intro p hp
    rw [List.mem_map] at hp
    rcases hp with ⟨r, hr, rfl⟩
    intro hCond
    rw [Bool.and_eq_true, Bool.and_eq_true] at hCond
    rcases hCond with ⟨⟨hAct, hMod⟩, hOut⟩
    simp only [beq_iff_eq] at hAct hMod
    unfold rules buildCluster1DeonticRules at hr
    dsimp only at hr
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr
    rcases hr with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exfalso; revert hMod; dsimp only; decide
    · exfalso; revert hMod; dsimp only; decide
    · -- R3: ACT_PAY_SV, .obligated
      by_cases hSv : max 0 inp.sv_contribution_due_cents = 0
      · have hSvBeq : (max 0 inp.sv_contribution_due_cents == 0) = true := beq_iff_eq.mpr hSv
        have hInact : triggerStatusCtx ctx
            { ruleId := 3, modality := .obligated, targetAction := ACT_PAY_SV, priorityRank := 2500,
              defeats := [], isContestedBridge := false,
              premise := if (max 0 inp.sv_contribution_due_cents == 0) then .knownFalse
                         else if inp.sv_due_date_contested then .contested 3 else .knownTrue,
              premiseEnvId := if (max 0 inp.sv_contribution_due_cents == 0) then 0
                              else if inp.sv_due_date_contested then 3 else 0,
              beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 } = .inactive := by
          unfold triggerStatusCtx
          simp [hSvBeq]
        unfold evalRuleOutcomeCtx at hOut
        rw [hInact] at hOut
        simp at hOut
      · have hSvPos : decide (max 0 inp.sv_contribution_due_cents > 0) = true := decide_eq_true (by omega)
        let r4 : NormRule :=
          { ruleId := 4, modality := .permitted, targetAction := ACT_PAY_SV, priorityRank := 2500,
            defeats := [3], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 11,
            beneficiary := .respondent, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
        have hR4Mem : r4 ∈ rules := by
          unfold rules buildCluster1DeonticRules
          dsimp only
          simp only [List.mem_cons]
          right; right; right; left
          dsimp [r4]
          simp [hSvPos, hdisc, hep, normEp, EpistemicVal.ofInts]
        have hR4Strict : triggerStatusCtx ctx r4 = .strict := by
          unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r4
          simp [decide_eq_true hAsOfLe]
        let r3Rule : NormRule :=
          { ruleId := 3, modality := .obligated, targetAction := ACT_PAY_SV, priorityRank := 2500,
            defeats := [], isContestedBridge := false,
            premise := if (max 0 inp.sv_contribution_due_cents == 0) then .knownFalse
                       else if inp.sv_due_date_contested then .contested 3 else .knownTrue,
            premiseEnvId := if (max 0 inp.sv_contribution_due_cents == 0) then 0
                            else if inp.sv_due_date_contested then 3 else 0,
            beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
        have hHasSD : hasStrictDefeaterCtx ctx rules r3Rule = true := by
          unfold hasStrictDefeaterCtx
          rw [List.any_eq_true]
          exact ⟨r4, hR4Mem, by simp [hR4Strict, defeatsRule, r4, r3Rule]⟩
        unfold evalRuleOutcomeCtx at hOut
        dsimp only at hOut
        by_cases hInact : triggerStatusCtx ctx r3Rule = .inactive
        · have hInactB : (triggerStatusCtx ctx r3Rule == .inactive) = true := beq_iff_eq.mpr hInact
          rw [hInactB] at hOut
          simp only [↓reduceIte] at hOut
          revert hOut; decide
        · have hInactB : (triggerStatusCtx ctx r3Rule == .inactive) = false := beq_false_of_ne hInact
          rw [hInactB, hHasSD] at hOut
          simp only [Bool.false_eq_true, ↓reduceIte] at hOut
          revert hOut; decide
    · exfalso; revert hMod; dsimp only; decide
    · exfalso; revert hMod; dsimp only; decide
    · exfalso; revert hMod; dsimp only; decide
    · exfalso; revert hMod; dsimp only; decide
    · exfalso; revert hMod; dsimp only; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_PAY_TAX]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_UPSTREAM]; decide
    · exfalso; revert hAct; dsimp only [ACT_PAY_SV, ACT_UPSTREAM]; decide
  have hNoStrictObl : hasStrictModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .obligated = false := by
    rw [zip_map_eq rules (evalRuleOutcomeCtx ctx rules)]
    rw [zip_map_eq rules (evalRuleOutcomeCtx ctx rules)] at hNoPossObl
    unfold hasStrictModality
    unfold hasPossibleModality at hNoPossObl
    rw [List.any_eq_false] at hNoPossObl ⊢
    intro p hp
    have hP := hNoPossObl p hp
    rcases p with ⟨r, out⟩
    simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hP ⊢
    rintro ⟨h1, h2⟩
    exact hP ⟨h1, Or.inr h2⟩
  refine ⟨by simp [hDb0], by simp [hDb0], ?_, ?_⟩
  · unfold evalDeonticQuery evalDeonticActionFromOutcomes
    dsimp only
    change (hasStrictModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .obligated &&
      hasStrictModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .forbidden) = false
    simp [hNoStrictObl]
  · unfold evalDeonticQuery evalDeonticActionFromOutcomes
    dsimp only
    change (hasPossibleModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .obligated &&
      hasPossibleModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .forbidden) = false
    simp [hNoPossObl]

-- Theorem 9: Mandatory InsO § 15b(5) / GmbHG § 30 strictly defeats permissive charter clause (Layer C)
theorem mandatory_15b5_gmbhg30_defeats_charter
    (inp : DirectorInsolvencyInput)
    (hlayerc : inp.enable_layer_c = true)
    (hcharter : inp.charter_authorizes_upstream = true)
    (hup : 0 < inp.upstream_payment_cents)
    (hbreach : (evalDirectorInsolvency2026 inp).illiquid_17 = true ∨
               (evalDirectorInsolvency2026 inp).gmbhg_30_stammkapital_breach = true)
    (hnocons : inp.upstream_adequate_consideration = false)
    (hasof : inp.as_of_ymd ≤ 99991231) :
    (evalDirectorInsolvency2026 inp).charter_clause_defeated_by_statute = true ∧
    (evalDirectorInsolvency2026 inp).deontic_upstream_forbidden_strict = true := by
  dsimp [evalDirectorInsolvency2026] at hbreach ⊢
  let epMode : Int := if inp.epistemic_mode == 1 then 1 else 0
  let rules := buildCluster1DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let dInp : DeonticQueryInput :=
    { rules := rules
      doAction := ACT_PAY_SV
      omitAction := ACT_FILE_15A
      contestedDimK := CONTESTED_DIM_K
      epistemicMode := EpistemicMode.ofInt epMode
      asOfYmd := asOfNat
      enableLayerB := inp.enable_layer_b
      enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  have hUpPos : decide (max 0 inp.upstream_payment_cents > 0) = true := decide_eq_true (by omega)
  have hBreachBool :
      ((gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
        decide (max 0 inp.liquidity_gap_duration_days > 21) &&
        !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0)) ||
       (decide (max 0 inp.upstream_payment_cents > 0) &&
        decide (inp.equity_cents - max 0 inp.upstream_payment_cents - max 1 inp.share_capital_cents < 0))) = true := by
    rcases hbreach with h1 | h2
    · rw [h1]; rfl
    · rw [h2]; simp
  let r11 : NormRule :=
    { ruleId := 11, modality := .forbidden, targetAction := ACT_UPSTREAM, priorityRank := 2500,
      defeats := [12], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 12,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  let r12 : NormRule :=
    { ruleId := 12, modality := .permitted, targetAction := ACT_UPSTREAM, priorityRank := 500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .respondent, ruleLayer := .layerCContract, validFromYmd := 0, validToYmd := 99991231 }
  have hR11Mem : r11 ∈ rules := by
    unfold rules buildCluster1DeonticRules
    dsimp only
    simp only [List.mem_cons]
    right; right; right; right; right; right; right; right; right; right; left
    dsimp [r11]
    rw [hBreachBool, hUpPos, hnocons]
    rfl
  have hR11Strict : triggerStatusCtx ctx r11 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r11
    simp [decide_eq_true hAsOfLe]
  have hR12Strict : triggerStatusCtx ctx r12 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r12
    simp [hlayerc, decide_eq_true hAsOfLe]
  have hR11NoDef : ∀ r2 ∈ rules, defeatsRule r2 r11 = false := by
    intro r2 hr2
    unfold rules buildCluster1DeonticRules at hr2
    dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [defeatsRule, r11, ACT_PAY_SV, ACT_PAY_TAX, ACT_UPSTREAM, opposes]
  have hR11Out : evalRuleOutcomeCtx ctx rules r11 = .undefeated := by
    unfold evalRuleOutcomeCtx
    rw [hR11Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r11 = false := by
      unfold hasStrictDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp [hR11NoDef r2 hr2]
    have hCD : hasContestedDefeaterCtx ctx rules r11 = false := by
      unfold hasContestedDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp [hR11NoDef r2 hr2]
    simp [hSD, hCD]
  have hR12Out : evalRuleOutcomeCtx ctx rules r12 = .defeated := by
    unfold evalRuleOutcomeCtx
    rw [hR12Strict]
    have hNotInact : (TriggerStatus.strict == TriggerStatus.inactive) = false := by decide
    have hHasSD : hasStrictDefeaterCtx ctx rules r12 = true := by
      unfold hasStrictDefeaterCtx
      rw [List.any_eq_true]
      exact ⟨r11, hR11Mem, by simp [hR11Strict, defeatsRule, r11, r12]⟩
    simp [hNotInact, hHasSD]
  have hGet11 : ((evalDeonticQuery dInp).ruleOutcomes.getD 11 .notTriggered) = .defeated := by
    unfold evalDeonticQuery
    dsimp only
    let f := evalRuleOutcomeCtx ctx rules
    change ((buildCluster1DeonticRules inp).map f).getD 11 .notTriggered = .defeated
    unfold buildCluster1DeonticRules
    dsimp only
    rw [getD_11_map_12]
    have hR12Eq :
        ({ ruleId := 12, modality := .permitted, targetAction := ACT_UPSTREAM, priorityRank := 500,
           defeats := [], isContestedBridge := false,
           premise := if inp.charter_authorizes_upstream then .knownTrue else .knownFalse,
           premiseEnvId := 0, beneficiary := .respondent, ruleLayer := .layerCContract,
           validFromYmd := 0, validToYmd := 99991231 } : NormRule) = r12 := by
      simp [r12, hcharter]
    change f _ = .defeated
    rw [hR12Eq]
    exact hR12Out
  have hUpForb : (evalDeonticActionCtx ctx rules ACT_UPSTREAM).strictForbidden = true := by
    unfold evalDeonticActionCtx evalDeonticActionFromOutcomes hasStrictModality
    rw [List.any_eq_true]
    exact ⟨(r11, .undefeated), List.mem_map.mpr ⟨r11, hR11Mem, by simp [hR11Out]⟩, by simp [r11]⟩
  refine ⟨?_, hUpForb⟩
  change ((evalDeonticQuery dInp).ruleOutcomes.getD 11 .notTriggered == .defeated) = true
  rw [hGet11]
  rfl

private theorem r6_inactive_under_zpo_missing
    (ctx : EvalContext) (hzpo : ctx.mode = .nonLiquetZPO)
    (cond : Bool) (eid : Nat) (b : Bool) :
    triggerStatusCtx ctx
      { ruleId := 6, modality := .permitted, targetAction := ACT_PAY_SV, priorityRank := 2500,
        defeats := [1], isContestedBridge := b,
        premise := EpistemicVal.ofInts (if cond then 1 else 0) eid 1,
        premiseEnvId := eid, beneficiary := .respondent, ruleLayer := .layerBRichterrecht,
        validFromYmd := 20210101, validToYmd := 99991231 } = .inactive := by
  cases cond
  · simp [triggerStatusCtx, EpistemicVal.ofInts, hzpo]
  · simp [triggerStatusCtx, EpistemicVal.ofInts, hzpo]; intro _; rfl

-- Theorem 10: ZPO Non-Liquet burden failure denies unproven MissingFact Sorgfalt § 15b(2) defense
theorem non_liquet_zpo_fails_unproven_sorgfalt_defense
    (inp : DirectorInsolvencyInput)
    (hzpo : inp.epistemic_mode = 1)
    (hsorg : inp.sorgfalt_epistemic = 1)
    (hpost : 20210101 ≤ inp.as_of_ymd ∧ inp.as_of_ymd ≤ 99991231)
    (hill : (evalDirectorInsolvency2026 inp).illiquid_17 = true)
    (hsv : 0 < inp.sv_contribution_due_cents)
    (huncontested : inp.sv_due_date_contested = false)
    (hnodisc : inp.self_disclosure_266a6_filed = false)
    (hunfiled : inp.petition_filed = false) :
    (evalDirectorInsolvency2026 inp).deontic_sv_strict_double_bind = true ∧
    (evalDirectorInsolvency2026 inp).sv_double_bind_strict = true ∧
    (evalDirectorInsolvency2026 inp).missing_evidence_count ≥ 1 := by
  dsimp [evalDirectorInsolvency2026] at hill ⊢
  have hEpMode : (if inp.epistemic_mode == 1 then (1 : Int) else 0) = 1 := by simp [hzpo]
  have hSvMax : max 0 inp.sv_contribution_due_cents > 0 := by omega
  have hInsTrue : (gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) &&
      decide (max 0 inp.liquidity_gap_duration_days > 21) &&
      !burdenOk (normEp inp.creditor_deferral_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) ||
    decide (max 0 inp.assets_cents < max 0 (max 0 inp.liabilities_cents - max 0 inp.subordinated_loans_19_2_cents)) &&
      !inp.fortfuehrungsprognose_positive) = true := by
    rw [hill]; rfl
  have hBurdenFail : burdenOk (normEp inp.sorgfalt_epistemic) (if inp.epistemic_mode == 1 then 1 else 0) = false := by
    simp [hzpo, hsorg, normEp, burdenOk]
  have hAllDb : ∀ m, m < 32 → (evalOneCorner (buildCornerParams inp) m).doubleBind = true := by
    intro m _
    unfold evalOneCorner buildCornerParams
    have hPreFalse : decide (max 0 inp.as_of_ymd < SANINSFOG_EFFECTIVE_YMD) = false := by
      unfold SANINSFOG_EFFECTIVE_YMD
      exact decide_eq_false (by omega)
    have hSvB : decide (max 0 inp.sv_contribution_due_cents > 0) = true := decide_eq_true hSvMax
    dsimp only
    rw [hPreFalse, hInsTrue, hSvB, huncontested, hnodisc, hunfiled, hBurdenFail]
    simp only [Bool.false_eq_true, ↓reduceIte, Bool.not_false, Bool.not_true,
      Bool.true_and, Bool.and_true, Bool.false_and, Bool.and_false, Bool.or_false, Bool.or_true]
  have hDb32 := evalCornersAux_doubleBind_all (buildCornerParams inp) hAllDb 32
    { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 } (by omega)
  dsimp only at hDb32
  let rules := buildCluster1DeonticRules inp
  let asOfNat := Int.toNat (max 0 inp.as_of_ymd)
  let dInp : DeonticQueryInput :=
    { rules := rules
      doAction := ACT_PAY_SV
      omitAction := ACT_FILE_15A
      contestedDimK := CONTESTED_DIM_K
      epistemicMode := EpistemicMode.ofInt (if inp.epistemic_mode == 1 then 1 else 0)
      asOfYmd := asOfNat
      enableLayerB := inp.enable_layer_b
      enableLayerC := inp.enable_layer_c }
  let ctx := EvalContext.ofInput dInp
  have hCtxMode : ctx.mode = .nonLiquetZPO := by
    dsimp [ctx, dInp, EvalContext.ofInput]
    rw [hEpMode]
    rfl
  have hAsOfGe : 20210101 ≤ asOfNat := by dsimp [asOfNat]; omega
  have hAsOfLe : asOfNat ≤ 99991231 := by dsimp [asOfNat]; omega
  let r1 : NormRule :=
    { ruleId := 1, modality := .forbidden, targetAction := ACT_PAY_SV, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 20210101, validToYmd := 99991231 }
  let r3 : NormRule :=
    { ruleId := 3, modality := .obligated, targetAction := ACT_PAY_SV, priorityRank := 2500,
      defeats := [], isContestedBridge := false, premise := .knownTrue, premiseEnvId := 0,
      beneficiary := .claimant, ruleLayer := .layerALiteral, validFromYmd := 0, validToYmd := 99991231 }
  have hR1Mem : r1 ∈ rules := by
    unfold rules buildCluster1DeonticRules
    dsimp only
    have hSvB : decide (max 0 inp.sv_contribution_due_cents > 0) = true := decide_eq_true hSvMax
    simp only [List.mem_cons]
    left
    dsimp [r1]
    rw [hInsTrue, hSvB]
    rfl
  have hR3Mem : r3 ∈ rules := by
    unfold rules buildCluster1DeonticRules
    dsimp only
    have hSvNe : (max 0 inp.sv_contribution_due_cents == 0) = false := beq_false_of_ne (by omega)
    simp only [List.mem_cons]
    right; right; left
    dsimp [r3]
    simp [hSvNe, huncontested]
  have hR1Strict : triggerStatusCtx ctx r1 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r1
    simp [decide_eq_true hAsOfGe, decide_eq_true hAsOfLe]
  have hR3Strict : triggerStatusCtx ctx r3 = .strict := by
    unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput r3
    simp [decide_eq_true hAsOfLe]
  have hR1NoDef : ∀ r2 ∈ rules, defeatsRule r2 r1 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster1DeonticRules at hr2
    dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, opposes]; decide
    · unfold triggerStatusCtx; simp [hunfiled]
    · have hSorg1 : normEp inp.sorgfalt_epistemic = 1 := by simp [hsorg, normEp]
      rw [hSorg1]
      exact r6_inactive_under_zpo_missing ctx hCtxMode _ _ _
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, opposes]; decide
    · unfold triggerStatusCtx isRuleActiveInCtx ctx dInp EvalContext.ofInput
      have hNotLe : decide (asOfNat ≤ 20201231) = false := decide_eq_false (by omega)
      simp [hNotLe]
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r1, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
  have hR3NoDef : ∀ r2 ∈ rules, defeatsRule r2 r3 = true → triggerStatusCtx ctx r2 = .inactive := by
    intro r2 hr2 hDef
    unfold rules buildCluster1DeonticRules at hr2
    dsimp only at hr2
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hr2
    rcases hr2 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · simp only [defeatsRule, bne_self_eq_false, Bool.false_and] at hDef; contradiction
    · unfold triggerStatusCtx; simp [hnodisc, EpistemicVal.ofInts]
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_PAY_TAX, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
    · exfalso; revert hDef; dsimp only [defeatsRule, r3, ACT_PAY_SV, ACT_UPSTREAM, opposes]; decide
  have hR1Out : evalRuleOutcomeCtx ctx rules r1 = .undefeated := by
    unfold evalRuleOutcomeCtx
    rw [hR1Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r1 = false := by
      unfold hasStrictDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR1NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r1 = false := by
      unfold hasContestedDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR1NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    simp [hSD, hCD]
  have hR3Out : evalRuleOutcomeCtx ctx rules r3 = .undefeated := by
    unfold evalRuleOutcomeCtx
    rw [hR3Strict]
    have hSD : hasStrictDefeaterCtx ctx rules r3 = false := by
      unfold hasStrictDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR3NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    have hCD : hasContestedDefeaterCtx ctx rules r3 = false := by
      unfold hasContestedDefeaterCtx
      rw [List.any_eq_false]
      intro r2 hr2
      simp only [Bool.and_eq_true, beq_iff_eq]
      rintro ⟨hSt, hD⟩
      have hIn := hR3NoDef r2 hr2 hD
      rw [hIn] at hSt; contradiction
    simp [hSD, hCD]
  have hDeontic : (evalDeonticQuery dInp).doStatus.normativeDeadlockStrict = true := by
    unfold evalDeonticQuery evalDeonticActionFromOutcomes
    dsimp only
    change (hasStrictModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .obligated &&
      hasStrictModality (rules.zip (rules.map (evalRuleOutcomeCtx ctx rules))) ACT_PAY_SV .forbidden) = true
    rw [zip_map_eq rules (evalRuleOutcomeCtx ctx rules)]
    have hObl : hasStrictModality (rules.map fun r => (r, evalRuleOutcomeCtx ctx rules r)) ACT_PAY_SV .obligated = true := by
      unfold hasStrictModality
      rw [List.any_eq_true]
      exact ⟨(r3, .undefeated), List.mem_map.mpr ⟨r3, hR3Mem, by simp [hR3Out]⟩, by simp [r3]⟩
    have hForb : hasStrictModality (rules.map fun r => (r, evalRuleOutcomeCtx ctx rules r)) ACT_PAY_SV .forbidden = true := by
      unfold hasStrictModality
      rw [List.any_eq_true]
      exact ⟨(r1, .undefeated), List.mem_map.mpr ⟨r1, hR1Mem, by simp [hR1Out]⟩, by simp [r1]⟩
    simp [hObl, hForb]
  have hMissBit0 : Nat.testBit
      (bitNat 0 (!inp.petition_filed && inp.sorgfalt_epistemic == 1) +
       bitNat 1 (max 0 inp.sv_contribution_due_cents > 0 && inp.self_disclosure_266a6_filed && inp.disclosure_266a6_epistemic == 1) +
       bitNat 2 (max 0 inp.upstream_payment_cents > 0 && inp.upstream_adequate_consideration && inp.upstream_consideration_epistemic == 1) +
       bitNat 3 (gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) && decide (max 0 inp.liquidity_gap_duration_days > 21) && inp.creditor_deferral_epistemic == 1)) 0 = true := by
    simp only [hunfiled, hsorg, bitNat, Bool.not_false, Bool.true_and, beq_self_eq_true]
    cases (decide (max 0 inp.sv_contribution_due_cents > 0) && inp.self_disclosure_266a6_filed && (inp.disclosure_266a6_epistemic == 1)) <;>
    cases (decide (max 0 inp.upstream_payment_cents > 0) && inp.upstream_adequate_consideration && (inp.upstream_consideration_epistemic == 1)) <;>
    cases (gapGe10Pct (max 0 inp.due_obligations_cents) (max 0 inp.liquid_assets_3w_cents) && decide (max 0 inp.liquidity_gap_duration_days > 21) && (inp.creditor_deferral_epistemic == 1)) <;>
    decide
  refine ⟨hDeontic, by simp [hDb32], ?_⟩
  unfold popcount4
  simp only [hInsTrue, Bool.true_and]
  rw [hMissBit0]
  simp only [↓reduceIte]
  cases Nat.testBit _ 1 <;> cases Nat.testBit _ 2 <;> cases Nat.testBit _ 3 <;>
    simp only [Bool.false_eq_true, ↓reduceIte] <;> omega

-- Lemmas for Theorem 11 & Theorem 12
private theorem evalCornersAux_safe_db_bounds (p : CornerParams) :
    ∀ n acc,
      0 ≤ acc.safeCorners →
      0 ≤ acc.doubleBindCorners →
      (evalCornersAux p n acc).safeCorners + (evalCornersAux p n acc).doubleBindCorners ≤
        acc.safeCorners + acc.doubleBindCorners + Int.ofNat n ∧
      0 ≤ (evalCornersAux p n acc).doubleBindCorners := by
  intro n
  induction n with
  | zero =>
      intro acc hS hD
      unfold evalCornersAux
      have hZ : Int.ofNat 0 = 0 := rfl
      rw [hZ]
      omega
  | succ k ih =>
      intro acc hS hD
      unfold evalCornersAux
      have hDisjoint : ¬ ((evalOneCorner p k).safe = true ∧ (evalOneCorner p k).doubleBind = true) := by
        unfold evalOneCorner
        intro ⟨h1, h2⟩
        dsimp only at h1 h2
        rw [h2] at h1
        simp at h1
      have hS' : 0 ≤ acc.safeCorners + (if (evalOneCorner p k).safe then 1 else 0) := by
        cases hSafeK : (evalOneCorner p k).safe
        · simp only [Bool.false_eq_true, ↓reduceIte]; omega
        · simp only [↓reduceIte]; omega
      have hD' : 0 ≤ acc.doubleBindCorners + (if (evalOneCorner p k).doubleBind then 1 else 0) := by
        cases hDbK : (evalOneCorner p k).doubleBind
        · simp only [Bool.false_eq_true, ↓reduceIte]; omega
        · simp only [↓reduceIte]; omega
      have hStep := ih
        { safeCorners := acc.safeCorners + (if (evalOneCorner p k).safe then 1 else 0)
          doubleBindCorners := acc.doubleBindCorners + (if (evalOneCorner p k).doubleBind then 1 else 0)
          taxShieldCorners := acc.taxShieldCorners + (if (evalOneCorner p k).taxShield then 1 else 0)
          upstreamLiableCorners := acc.upstreamLiableCorners + (if (evalOneCorner p k).upstreamLiable then 1 else 0) }
        hS' hD'
      dsimp only at hStep
      have hSucc : Int.ofNat (k + 1) = Int.ofNat k + 1 := rfl
      rw [hSucc]
      cases hs : (evalOneCorner p k).safe <;> cases hd : (evalOneCorner p k).doubleBind
      · simp only [hs, hd, Bool.false_eq_true, ↓reduceIte] at hStep ⊢; omega
      · simp only [hs, hd, Bool.false_eq_true, ↓reduceIte] at hStep ⊢; omega
      · simp only [hs, hd, Bool.false_eq_true, ↓reduceIte] at hStep ⊢; omega
      · exact False.elim (hDisjoint ⟨hs, hd⟩)

-- Theorem 12: Universal safety across all 32 corners implies 32 safe and 0 double-bind corners
theorem universally_safe_implies_zero_double_bind_and_32_safe
    (inp : DirectorInsolvencyInput)
    (h : (evalDirectorInsolvency2026 inp).universally_safe_all_32_corners = true) :
    (evalDirectorInsolvency2026 inp).safe_corners_sv_count = 32 ∧
    (evalDirectorInsolvency2026 inp).double_bind_corners_count = 0 ∧
    (evalDirectorInsolvency2026 inp).sv_double_bind_strict = false ∧
    (evalDirectorInsolvency2026 inp).sv_double_bind_possible = false := by
  dsimp [evalDirectorInsolvency2026] at h ⊢
  have hSafe32 : (evalCornersAux (buildCornerParams inp) 32
      { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 }).safeCorners = 32 := by
    simpa [beq_iff_eq] using h
  have hBnd := evalCornersAux_safe_db_bounds (buildCornerParams inp) 32
    { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 }
    (Int.le_refl 0) (Int.le_refl 0)
  dsimp only at hBnd
  have h32 : Int.ofNat 32 = 32 := rfl
  rw [h32] at hBnd
  have hDb0 : (evalCornersAux (buildCornerParams inp) 32
      { safeCorners := 0, doubleBindCorners := 0, taxShieldCorners := 0, upstreamLiableCorners := 0 }).doubleBindCorners = 0 := by
    omega
  refine ⟨hSafe32, hDb0, by simp [hDb0], by simp [hDb0]⟩

private def ValidSynthCand (inp : DirectorInsolvencyInput) (c : SynthCand) : Prop :=
  isValidSynthMask inp c.mask = true ∧
  c.summary = evalCornerSummaryOnly (patchInputC1 inp c.mask) ∧
  c.summary.safeCorners = 32 ∧
  c.cost = maskCostCents c.mask

private theorem searchSynthAux_preserves_valid
    (inp : DirectorInsolvencyInput) (ms : List Nat) (best? : Option SynthCand)
    (hInv : ∀ a, best? = some a → ValidSynthCand inp a) :
    ∀ b, searchSynthAux inp ms best? = some b →
      ValidSynthCand inp b ∧ (∀ a, best? = some a → b.cost ≤ a.cost) := by
  induction ms generalizing best? with
  | nil =>
      intro b hb
      unfold searchSynthAux at hb
      refine ⟨hInv b hb, ?_⟩
      intro a ha
      rw [ha] at hb
      injection hb with hEq
      rw [hEq]
      exact Int.le_refl _
  | cons m ms ih =>
      intro b hb
      unfold searchSynthAux at hb
      by_cases hVal : isValidSynthMask inp m = true
      · simp only [hVal, ↓reduceIte] at hb
        by_cases hSafe : (evalCornerSummaryOnly (patchInputC1 inp m)).safeCorners == 32
        · simp only [hSafe, ↓reduceIte] at hb
          let cand : SynthCand :=
            { mask := m, cost := maskCostCents m, summary := evalCornerSummaryOnly (patchInputC1 inp m) }
          have hCandValid : ValidSynthCand inp cand :=
            ⟨hVal, rfl, by simpa [beq_iff_eq] using hSafe, rfl⟩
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
              by_cases hBet : betterSynthCand cand cur = true
              · simp only [hBet, ↓reduceIte] at hb
                have hRec := ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
                refine ⟨hRec.1, fun a ha => ?_⟩
                injection ha with hEq
                rw [← hEq]
                have hLeCand : b.cost ≤ cand.cost := hRec.2 cand rfl
                have hCandCost : cand.cost = maskCostCents m := rfl
                unfold betterSynthCand at hBet
                simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hBet
                rw [hCandCost] at hLeCand
                rcases hBet with hLt | ⟨hEqCost, _⟩ <;> omega
              · simp only [hBet, Bool.false_eq_true, ↓reduceIte] at hb
                have hRec := ih (some cur) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) b hb
                refine ⟨hRec.1, fun a ha => ?_⟩
                injection ha with hEq
                rw [← hEq]
                exact hRec.2 cur rfl
        · simp only [hSafe, Bool.false_eq_true, ↓reduceIte] at hb
          exact ih best? hInv b hb
      · simp only [hVal, Bool.false_eq_true, ↓reduceIte] at hb
        exact ih best? hInv b hb

private theorem searchSynthAux_non_none (inp : DirectorInsolvencyInput) (ms : List Nat) (c : SynthCand) :
    ∃ b, searchSynthAux inp ms (some c) = some b := by
  induction ms generalizing c with
  | nil => exact ⟨c, rfl⟩
  | cons x xs ih =>
      unfold searchSynthAux
      by_cases h1 : isValidSynthMask inp x = true
      · simp only [h1, ↓reduceIte]
        by_cases h2 : (evalCornerSummaryOnly (patchInputC1 inp x)).safeCorners == 32
        · simp only [h2, ↓reduceIte]
          by_cases h3 : betterSynthCand
              { mask := x, cost := maskCostCents x, summary := evalCornerSummaryOnly (patchInputC1 inp x) } c = true
          · simp only [h3, ↓reduceIte]; exact ih _
          · simp only [h3, Bool.false_eq_true, ↓reduceIte]; exact ih _
        · simp only [h2, Bool.false_eq_true, ↓reduceIte]; exact ih _
      · simp only [h1, Bool.false_eq_true, ↓reduceIte]; exact ih _

private theorem searchSynthAux_finds_optimal
    (inp : DirectorInsolvencyInput) (ms : List Nat) (best? : Option SynthCand)
    (hInv : ∀ a, best? = some a → ValidSynthCand inp a) :
    ∀ m ∈ ms, isValidSynthMask inp m = true →
      (evalCornerSummaryOnly (patchInputC1 inp m)).safeCorners = 32 →
      ∃ b, searchSynthAux inp ms best? = some b ∧ b.cost ≤ maskCostCents m := by
  induction ms generalizing best? with
  | nil => intro m hm; cases hm
  | cons hd tl ih =>
      intro m hm hVal hSafe
      unfold searchSynthAux
      rcases List.mem_cons.mp hm with rfl | hmTl
      · have hSafeEq : ((evalCornerSummaryOnly (patchInputC1 inp m)).safeCorners == 32) = true :=
          beq_iff_eq.mpr hSafe
        simp only [hVal, hSafeEq, ↓reduceIte]
        let cand : SynthCand :=
          { mask := m, cost := maskCostCents m, summary := evalCornerSummaryOnly (patchInputC1 inp m) }
        have hCandValid : ValidSynthCand inp cand := ⟨hVal, rfl, hSafe, rfl⟩
        cases hBest : best? with
        | none =>
            dsimp only
            rcases searchSynthAux_non_none inp tl cand with ⟨b, hb⟩
            have hPres := searchSynthAux_preserves_valid inp tl (some cand)
              (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
            exact ⟨b, hb, hPres.2 cand rfl⟩
        | some cur =>
            dsimp only
            have hCurValid := hInv cur hBest
            by_cases hBet : betterSynthCand cand cur = true
            · simp only [hBet, ↓reduceIte]
              rcases searchSynthAux_non_none inp tl cand with ⟨b, hb⟩
              have hPres := searchSynthAux_preserves_valid inp tl (some cand)
                (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) b hb
              exact ⟨b, hb, hPres.2 cand rfl⟩
            · simp only [hBet, Bool.false_eq_true, ↓reduceIte]
              rcases searchSynthAux_non_none inp tl cur with ⟨b, hb⟩
              have hPres := searchSynthAux_preserves_valid inp tl (some cur)
                (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) b hb
              have hBetF : betterSynthCand cand cur = false := Bool.eq_false_iff.mpr hBet
              have hCurLeCand : cur.cost ≤ maskCostCents m := by
                unfold betterSynthCand at hBetF
                simp only [Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not,
                  beq_eq_false_iff_ne] at hBetF
                omega
              exact ⟨b, hb, Int.le_trans (hPres.2 cur rfl) hCurLeCand⟩
      · by_cases hHdVal : isValidSynthMask inp hd = true
        · simp only [hHdVal, ↓reduceIte]
          by_cases hHdSafe : (evalCornerSummaryOnly (patchInputC1 inp hd)).safeCorners == 32
          · simp only [hHdSafe, ↓reduceIte]
            let cand : SynthCand :=
              { mask := hd, cost := maskCostCents hd, summary := evalCornerSummaryOnly (patchInputC1 inp hd) }
            have hCandValid : ValidSynthCand inp cand :=
              ⟨hHdVal, rfl, by simpa [beq_iff_eq] using hHdSafe, rfl⟩
            cases hBest : best? with
            | none =>
                exact ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) m hmTl hVal hSafe
            | some cur =>
                have hCurValid := hInv cur hBest
                by_cases hBet : betterSynthCand cand cur = true
                · simp only [hBet, ↓reduceIte]
                  exact ih (some cand) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCandValid) m hmTl hVal hSafe
                · simp only [hBet, Bool.false_eq_true, ↓reduceIte]
                  exact ih (some cur) (fun a ha => by injection ha with hEq; rw [← hEq]; exact hCurValid) m hmTl hVal hSafe
          · simp only [hHdSafe, Bool.false_eq_true, ↓reduceIte]
            exact ih best? hInv m hmTl hVal hSafe
        · simp only [hHdVal, Bool.false_eq_true, ↓reduceIte]
          exact ih best? hInv m hmTl hVal hSafe

-- Theorem 11: Survival synthesizer soundness, completeness, and cost-optimality
theorem survival_synth_correctness (inp : DirectorInsolvencyInput) :
    let syn := synthesizeSurvivalPlanC1 inp
    (syn.found = true →
      (evalDirectorInsolvency2026 (patchInputC1 inp (Int.toNat syn.action_mask))).universally_safe_all_32_corners = true ∧
      syn.universally_safe_after = true ∧
      syn.safe_corners_after = 32 ∧
      syn.double_bind_corners_after = 0 ∧
      ∀ m : Nat, m < 32 → isValidSynthMask inp m = true →
        (evalDirectorInsolvency2026 (patchInputC1 inp m)).universally_safe_all_32_corners = true →
        syn.total_cost_cents ≤ maskCostCents m) ∧
    (syn.found = false →
      ∀ m : Nat, m < 32 → isValidSynthMask inp m = true →
        (evalDirectorInsolvency2026 (patchInputC1 inp m)).universally_safe_all_32_corners = false) := by
  dsimp only [synthesizeSurvivalPlanC1]
  cases hSearch : searchSynthAux inp (List.range 32) none with
  | none =>
      dsimp only
      refine ⟨fun h => by contradiction, fun _ m hm hVal => ?_⟩
      by_cases hSafe : (evalDirectorInsolvency2026 (patchInputC1 inp m)).universally_safe_all_32_corners = true
      · exfalso
        have hSum32 : (evalCornerSummaryOnly (patchInputC1 inp m)).safeCorners = 32 := by
          simpa [evalDirectorInsolvency2026, evalCornerSummaryOnly, beq_iff_eq] using hSafe
        have hOpt := searchSynthAux_finds_optimal inp (List.range 32) none (fun _ h => by contradiction)
          m (List.mem_range.mpr hm) hVal hSum32
        rcases hOpt with ⟨b, hb, _⟩
        rw [hSearch] at hb
        contradiction
      · exact Bool.eq_false_iff.mpr hSafe
  | some best =>
      dsimp only
      have hValid := (searchSynthAux_preserves_valid inp (List.range 32) none
        (fun _ h => by contradiction) best hSearch).1
      rcases hValid with ⟨_, hSumEq, hSafe32, hCostEq⟩
      have hPatchedUniv :
          (evalDirectorInsolvency2026 (patchInputC1 inp best.mask)).universally_safe_all_32_corners = true := by
        change ((evalCornerSummaryOnly (patchInputC1 inp best.mask)).safeCorners == 32) = true
        rw [← hSumEq, hSafe32]
        rfl
      have hZeroDb := (universally_safe_implies_zero_double_bind_and_32_safe
        (patchInputC1 inp best.mask) hPatchedUniv).2.1
      have hDbEq : best.summary.doubleBindCorners = 0 := by
        rw [hSumEq]
        exact hZeroDb
      refine ⟨fun _ => ?_, fun h => by contradiction⟩
      refine ⟨?_, ?_, hSafe32, hDbEq, ?_⟩
      · simpa [Int.toNat_ofNat] using hPatchedUniv
      · simp [hSafe32]
      · intro m hm hVal hMSafe
        have hMSum32 : (evalCornerSummaryOnly (patchInputC1 inp m)).safeCorners = 32 := by
          simpa [evalDirectorInsolvency2026, evalCornerSummaryOnly, beq_iff_eq] using hMSafe
        have hOpt := searchSynthAux_finds_optimal inp (List.range 32) none (fun _ h => by contradiction)
          m (List.mem_range.mpr hm) hVal hMSum32
        rcases hOpt with ⟨b, hb, hLe⟩
        rw [hSearch] at hb
        injection hb with hEq
        rw [← hEq] at hLe
        exact hLe

-- Theorem 13 (Bonus): HGB § 268(3) uncovered negative equity strictly implies GmbHG § 49(3) half-capital loss
theorem hgb268_3_implies_gmbhg49_3_half_capital_loss
    (inp : DirectorInsolvencyInput)
    (h : (evalDirectorInsolvency2026 inp).hgb_268_3_uncovered_deficit = true) :
    (evalDirectorInsolvency2026 inp).gmbhg_49_3_half_capital_loss = true := by
  dsimp [evalDirectorInsolvency2026] at h ⊢
  simp only [decide_eq_true_eq] at h ⊢
  omega

-- =========================================================================
-- Nicht-Leerheit Witness: Joint Satisfiability of All Theorem Preconditions
-- =========================================================================

private def witnessBaseInput : DirectorInsolvencyInput :=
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

theorem nicht_leerheit_all_theorem_preconditions :
    ∃ (due : Int)
      (inpCliff inpPre inpTimely inpDay22 inpCtd inpCharter inpZpo inpUniv inpNegEq : DirectorInsolvencyInput),
      -- Theorem 2
      (0 < due) ∧
      -- Theorem 3
      (0 < inpCliff.due_obligations_cents ∧
       inpCliff.liquid_assets_3w_cents = minSafeLiq inpCliff.due_obligations_cents) ∧
      -- Theorem 4 & 6
      ((evalDirectorInsolvency2026 inpTimely).insolvency_occurred = true ∧
       20210101 ≤ inpTimely.as_of_ymd ∧ inpTimely.as_of_ymd ≤ 99991231 ∧
       0 < inpTimely.tax_claim_due_cents ∧
       inpTimely.insolvency_opened_or_non_fault_rejection = true ∧
       max 0 inpTimely.days_since_insolvency ≤ (evalDirectorInsolvency2026 inpTimely).base_limit_days ∧
       (inpTimely.petition_filed = true ∨ inpTimely.restructuring_measures_viable = true)) ∧
      -- Theorem 5
      (max 0 inpPre.as_of_ymd < 20210101) ∧
      -- Theorem 7
      (20210101 ≤ inpDay22.as_of_ymd ∧ inpDay22.as_of_ymd ≤ 99991231 ∧
       (evalDirectorInsolvency2026 inpDay22).illiquid_17 = true ∧
       0 < inpDay22.sv_contribution_due_cents ∧
       inpDay22.sv_due_date_contested = false ∧
       inpDay22.self_disclosure_266a6_filed = false ∧
       inpDay22.petition_filed = false ∧
       21 < inpDay22.days_since_insolvency) ∧
      -- Theorem 8
      (inpCtd.self_disclosure_266a6_filed = true ∧
       inpCtd.disclosure_266a6_epistemic = 3 ∧
       inpCtd.as_of_ymd ≤ 99991231) ∧
      -- Theorem 9
      (inpCharter.enable_layer_c = true ∧
       inpCharter.charter_authorizes_upstream = true ∧
       0 < inpCharter.upstream_payment_cents ∧
       ((evalDirectorInsolvency2026 inpCharter).illiquid_17 = true ∨
        (evalDirectorInsolvency2026 inpCharter).gmbhg_30_stammkapital_breach = true) ∧
       inpCharter.upstream_adequate_consideration = false ∧
       inpCharter.as_of_ymd ≤ 99991231) ∧
      -- Theorem 10
      (inpZpo.epistemic_mode = 1 ∧
       inpZpo.sorgfalt_epistemic = 1 ∧
       20210101 ≤ inpZpo.as_of_ymd ∧ inpZpo.as_of_ymd ≤ 99991231 ∧
       (evalDirectorInsolvency2026 inpZpo).illiquid_17 = true ∧
       0 < inpZpo.sv_contribution_due_cents ∧
       inpZpo.sv_due_date_contested = false ∧
       inpZpo.self_disclosure_266a6_filed = false ∧
       inpZpo.petition_filed = false) ∧
      -- Theorem 12
      ((evalDirectorInsolvency2026 inpUniv).universally_safe_all_32_corners = true) ∧
      -- Theorem 13
      ((evalDirectorInsolvency2026 inpNegEq).hgb_268_3_uncovered_deficit = true) := by
  refine ⟨10000000,
    { witnessBaseInput with liquid_assets_3w_cents := 9000001 },
    { witnessBaseInput with as_of_ymd := 20190615, restructuring_plan_certified := true },
    witnessBaseInput,
    { witnessBaseInput with days_since_insolvency := 22 },
    { witnessBaseInput with petition_filed := true, self_disclosure_266a6_filed := true },
    { witnessBaseInput with
      liquid_assets_3w_cents := 9500000
      assets_cents := 60000000
      equity_cents := 3000000
      upstream_payment_cents := 500001
      charter_authorizes_upstream := true },
    { witnessBaseInput with tax_claim_due_cents := 0, sorgfalt_epistemic := 1 },
    { witnessBaseInput with liquid_assets_3w_cents := 9000001 },
    { witnessBaseInput with liquid_assets_3w_cents := 9500000, equity_cents := -1 },
    ?_⟩
  decide

end NormVM.DirectorInsolvency2026
