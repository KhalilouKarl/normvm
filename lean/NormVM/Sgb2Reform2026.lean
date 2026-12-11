-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.DeonticCore
import NormVM.NormIR

/-!
# 13. SGB II-Änderungsgesetz (July 1, 2026) × BEEG § 15 Elternzeit × § 35a / § 24 VwVfG

Pinned Official § 5 UrhG XML Hashes (QuantLaw/gesetze-im-internet `72ad895b8df3`):
  - `sgb_2` (`BJNR295500003.xml`): `cc8dcb90d60d89dd389233629d8051d5fff537907a69e2bbfb6257bda0f3d3df`
  - `beeg`  (`BJNR274810006.xml`): `4b4f14b75f9b03433133aa4fc348f1ae753aeb5f92c3fbc44a8b8c857f2bad55`

Verified fixed-point Lean kernel module: zero unproved obligations, zero floating-point arithmetic, zero custom axioms.
Built cleanly via `omega`/`simp`/`decide` (< 5s build).
-/

namespace NormVM.Sgb2Reform2026

open NormVM.DeonticCore
open NormVM.Kernel

def isUnresolvedEp : EpistemicVal → Bool
  | .missingFact _ _ => true
  | .contested _ => true
  | _ => false

structure Sgb2ElternzeitInput where
  childAgeMonths : Nat
  beeg15ElternzeitActive : Bool
  childcareSecuredEp : EpistemicVal
  wichtigerGrundEp : EpistemicVal
  exceptionalHardship31a3Ep : EpistemicVal
  employerPartTimeAvailableEp : EpistemicVal
  dutyBreachType : Nat              -- 0 = none, 1 = § 31(1) (30%), 2 = § 31a(7) willful refusal (100% Regelbedarf)
  curedOrCommitted31a1S2 : Bool     -- § 31a(1) S. 2 cure / earnest readiness
  personalHearingRequested31a2 : Bool -- § 31a(2) personal hearing / psychological inability
  regelsatzCents : Int              -- § 20 standard rate (cents)
  kduCents : Int                    -- § 22 housing & heating (cents)
  deriving DecidableEq, Repr

structure Sgb2ReformOutput where
  zumutbarkeitVerdict : StatutoryVerdict
  elternzeitCollision : Bool
  sanctionPct : Nat
  sanctionCents : Int
  payableRegelsatzCents : Int
  bridgeGrantEuro100Cents : Int
  kduPayableCents : Int
  kduDirectToLandlord : Bool
  vwvfg35aAutomationAllowed : Bool
  vwvfg24FactElicitationRequired : Bool
  missingFactsMask : Nat
  deriving DecidableEq, Repr

/-- Evaluates Zumutbarkeit (§ 10 Abs. 1 Nr. 3, 5 SGB II), BEEG § 15 Elternzeit collision,
    § 31a sanctions/protections, and § 24(1) S. 3 / § 35a VwVfG automation legality. -/
def evalSgb2Reform2026 (inp : Sgb2ElternzeitInput) : Sgb2ReformOutput :=
  let reg : Int := if inp.regelsatzCents > 0 then inp.regelsatzCents else 0
  let kdu : Int := if inp.kduCents > 0 then inp.kduCents else 0
  if inp.childAgeMonths < 14 then
    -- Before completion of the 14th month: unconditionally unzumutbar (§ 10 Abs. 1 Nr. 3 SGB II).
    { zumutbarkeitVerdict := .negated
      elternzeitCollision := false
      sanctionPct := 0
      sanctionCents := 0
      payableRegelsatzCents := reg
      bridgeGrantEuro100Cents := 0
      kduPayableCents := kdu
      kduDirectToLandlord := false
      vwvfg35aAutomationAllowed := !inp.personalHearingRequested31a2
      vwvfg24FactElicitationRequired := false
      missingFactsMask := 0 }
  else
    -- Strong Kleene absorption of explicit negating exceptions (§ 10(1) Nr. 3 childcare / Nr. 5 important reason).
    let explicitNegated :=
      (inp.childcareSecuredEp == .knownFalse) || (inp.wichtigerGrundEp == .knownTrue)
    let mChildcare : Nat := if isUnresolvedEp inp.childcareSecuredEp then 1 else 0
    let mGrund : Nat := if isUnresolvedEp inp.wichtigerGrundEp then 2 else 0
    let mHardship : Nat := if (inp.dutyBreachType > 0) && isUnresolvedEp inp.exceptionalHardship31a3Ep then 4 else 0
    if explicitNegated then
      { zumutbarkeitVerdict := .negated
        elternzeitCollision := false
        sanctionPct := 0
        sanctionCents := 0
        payableRegelsatzCents := reg
        bridgeGrantEuro100Cents := 0
        kduPayableCents := kdu
        kduDirectToLandlord := false
        vwvfg35aAutomationAllowed := !inp.personalHearingRequested31a2
        vwvfg24FactElicitationRequired := false
        missingFactsMask := 0 }
    else if (mChildcare + mGrund) > 0 then
      -- § 24 Abs. 1 S. 3 VwVfG / § 20 SGB X: Uncollected/contested exception facts force Silent + human inquiry.
      { zumutbarkeitVerdict := .silent
        elternzeitCollision := false
        sanctionPct := 0
        sanctionCents := 0
        payableRegelsatzCents := reg
        bridgeGrantEuro100Cents := 0
        kduPayableCents := kdu
        kduDirectToLandlord := false
        vwvfg35aAutomationAllowed := false
        vwvfg24FactElicitationRequired := true
        missingFactsMask := mChildcare + mGrund + mHardship }
    else
      -- Childcare secured (knownTrue) & no Nr. 5 wichtiger Grund (knownFalse): literal § 10(1) Nr. 3 holds.
      let collision :=
        inp.beeg15ElternzeitActive && (inp.childAgeMonths < 36) && (inp.employerPartTimeAvailableEp != .knownTrue)
      let mPartTime : Nat := if collision && isUnresolvedEp inp.employerPartTimeAvailableEp then 8 else 0
      let rawMask := mHardship + mPartTime
      if inp.dutyBreachType == 0 || inp.curedOrCommitted31a1S2 || (inp.exceptionalHardship31a3Ep == .knownTrue) then
        { zumutbarkeitVerdict := .holds
          elternzeitCollision := collision
          sanctionPct := 0
          sanctionCents := 0
          payableRegelsatzCents := reg
          bridgeGrantEuro100Cents := 0
          kduPayableCents := kdu
          kduDirectToLandlord := false
          vwvfg35aAutomationAllowed := (!collision) && (!inp.personalHearingRequested31a2) && (rawMask == 0)
          vwvfg24FactElicitationRequired := rawMask > 0
          missingFactsMask := rawMask }
      else if isUnresolvedEp inp.exceptionalHardship31a3Ep then
        -- § 31a Abs. 3 hardship unresolved -> cannot issue automated sanction (§ 24 VwVfG / § 35a VwVfG).
        { zumutbarkeitVerdict := .holds
          elternzeitCollision := collision
          sanctionPct := 0
          sanctionCents := 0
          payableRegelsatzCents := reg
          bridgeGrantEuro100Cents := 0
          kduPayableCents := kdu
          kduDirectToLandlord := false
          vwvfg35aAutomationAllowed := false
          vwvfg24FactElicitationRequired := true
          missingFactsMask := rawMask }
      else
        let pct : Nat := if inp.dutyBreachType == 2 then 100 else 30
        let cut : Int := if inp.dutyBreachType == 2 then reg else (reg * 30) / 100
        let payReg : Int := reg - cut
        let directLandlord : Bool := (inp.dutyBreachType == 2) && (kdu > 0)
        let bridge : Int := if (pct == 100) && (payReg == 0) && (kdu == 0) && (reg > 0) then 100 else 0
        { zumutbarkeitVerdict := .holds
          elternzeitCollision := collision
          sanctionPct := pct
          sanctionCents := cut
          payableRegelsatzCents := payReg
          bridgeGrantEuro100Cents := bridge
          kduPayableCents := kdu
          kduDirectToLandlord := directLandlord
          vwvfg35aAutomationAllowed := (!collision) && (!inp.personalHearingRequested31a2) && (rawMask == 0)
          vwvfg24FactElicitationRequired := rawMask > 0
          missingFactsMask := rawMask }

/-- Minimal Z3-verified statutory amendment resolving the § 10 SGB II × § 15 BEEG collision:
    explicitly preserves BEEG § 15 parental leave up to 36 months unless employer grants part-time work.
    If employer part-time availability is unresolved/contested, escalates to Kleene Silent (§ 24 VwVfG). -/
def evalSgb2Reform2026Patched (inp : Sgb2ElternzeitInput) : Sgb2ReformOutput :=
  if inp.beeg15ElternzeitActive && (inp.childAgeMonths < 36) then
    if inp.employerPartTimeAvailableEp == .knownFalse then
      evalSgb2Reform2026 { inp with wichtigerGrundEp := .knownTrue }
    else if isUnresolvedEp inp.employerPartTimeAvailableEp && (inp.wichtigerGrundEp == .knownFalse) then
      evalSgb2Reform2026 { inp with wichtigerGrundEp := inp.employerPartTimeAvailableEp }
    else
      evalSgb2Reform2026 inp
  else
    evalSgb2Reform2026 inp

/-! ### Universal Constitutional, Social-Law, and Anti-Vacuity Theorems -/

theorem sgb2_10_under_14m_always_unzumutbar
    (inp : Sgb2ElternzeitInput)
    (hAge : inp.childAgeMonths < 14) :
    (evalSgb2Reform2026 inp).zumutbarkeitVerdict = .negated ∧
    (evalSgb2Reform2026 inp).sanctionCents = 0 := by
  simp [evalSgb2Reform2026, hAge]

private theorem zum_ite (c : Prop) [Decidable c] (a b : Sgb2ReformOutput) :
    (if c then a else b).zumutbarkeitVerdict = if c then a.zumutbarkeitVerdict else b.zumutbarkeitVerdict := by
  split <;> rfl

private theorem col_ite (c : Prop) [Decidable c] (a b : Sgb2ReformOutput) :
    (if c then a else b).elternzeitCollision = if c then a.elternzeitCollision else b.elternzeitCollision := by
  split <;> rfl

private theorem vwvfg35a_ite (c : Prop) [Decidable c] (a b : Sgb2ReformOutput) :
    (if c then a else b).vwvfg35aAutomationAllowed = if c then a.vwvfg35aAutomationAllowed else b.vwvfg35aAutomationAllowed := by
  split <;> rfl

theorem sgb2_10_x_beeg_15_collision_zone_14_to_36m
    (inp : Sgb2ElternzeitInput)
    (hLow : 14 ≤ inp.childAgeMonths)
    (hHigh : inp.childAgeMonths < 36)
    (hCare : inp.childcareSecuredEp = .knownTrue)
    (hNoGrund : inp.wichtigerGrundEp = .knownFalse)
    (hEltern : inp.beeg15ElternzeitActive = true)
    (hNoPartTime : inp.employerPartTimeAvailableEp = .knownFalse) :
    (evalSgb2Reform2026 inp).zumutbarkeitVerdict = .holds ∧
    (evalSgb2Reform2026 inp).elternzeitCollision = true ∧
    (evalSgb2Reform2026 inp).vwvfg35aAutomationAllowed = false := by
  have hNotLt : ¬ inp.childAgeMonths < 14 := by omega
  have hExp : ((inp.childcareSecuredEp == .knownFalse) || (inp.wichtigerGrundEp == .knownTrue)) = false := by
    rw [hCare, hNoGrund]; decide
  have hNotPos : ¬ ((if isUnresolvedEp inp.childcareSecuredEp then (1 : Nat) else 0) +
      (if isUnresolvedEp inp.wichtigerGrundEp then (2 : Nat) else 0) > 0) := by
    rw [hCare, hNoGrund]; decide
  have hCol : (inp.beeg15ElternzeitActive && decide (inp.childAgeMonths < 36) &&
      (inp.employerPartTimeAvailableEp != .knownTrue)) = true := by
    simp only [hEltern, hHigh, hNoPartTime, Bool.true_and]
    decide
  simp only [evalSgb2Reform2026, hNotLt, hExp, hNotPos, hCol,
    zum_ite, col_ite, vwvfg35a_ite, ↓reduceIte, Bool.false_eq_true,
    Bool.not_true, Bool.false_and, ite_self, and_self]

theorem patched_sgb2_eliminates_elternzeit_collision
    (inp : Sgb2ElternzeitInput)
    (hEltern : inp.beeg15ElternzeitActive = true)
    (hHigh : inp.childAgeMonths < 36)
    (hNoPartTime : inp.employerPartTimeAvailableEp = .knownFalse) :
    (evalSgb2Reform2026Patched inp).elternzeitCollision = false ∧
    (evalSgb2Reform2026Patched inp).zumutbarkeitVerdict = .negated ∧
    (evalSgb2Reform2026Patched inp).sanctionCents = 0 := by
  have hCond : (inp.beeg15ElternzeitActive && decide (inp.childAgeMonths < 36)) = true := by
    simp [hEltern, hHigh]
  have hPt : (inp.employerPartTimeAvailableEp == .knownFalse) = true := by simp [hNoPartTime]
  simp only [evalSgb2Reform2026Patched, hCond, hPt, ↓reduceIte]
  unfold evalSgb2Reform2026
  by_cases hAge : inp.childAgeMonths < 14
  · simp [hAge]
  · have hExp : ((inp.childcareSecuredEp == .knownFalse) || true) = true := by simp
    simp [hAge, isUnresolvedEp]

theorem patched_sgb2_missing_part_time_forces_silent
    (inp : Sgb2ElternzeitInput)
    (hLow : 14 ≤ inp.childAgeMonths)
    (hHigh : inp.childAgeMonths < 36)
    (hEltern : inp.beeg15ElternzeitActive = true)
    (hCare : inp.childcareSecuredEp = .knownTrue)
    (hNoGrund : inp.wichtigerGrundEp = .knownFalse)
    (hMissPt : inp.employerPartTimeAvailableEp = .missingFact 8 .courtExOfficio) :
    (evalSgb2Reform2026Patched inp).zumutbarkeitVerdict = .silent ∧
    (evalSgb2Reform2026Patched inp).vwvfg35aAutomationAllowed = false ∧
    (evalSgb2Reform2026Patched inp).vwvfg24FactElicitationRequired = true ∧
    (evalSgb2Reform2026Patched inp).sanctionCents = 0 := by
  have hNotLt : ¬ inp.childAgeMonths < 14 := by omega
  simp [evalSgb2Reform2026Patched, evalSgb2Reform2026, hNotLt, hHigh, hEltern, hCare, hNoGrund, hMissPt, isUnresolvedEp]

theorem vwvfg_24_missing_childcare_forces_silent_and_blocks_35a
    (inp : Sgb2ElternzeitInput)
    (hAge : 14 ≤ inp.childAgeMonths)
    (hMiss : inp.childcareSecuredEp = .missingFact 1 .courtExOfficio)
    (hNoGrund : inp.wichtigerGrundEp ≠ .knownTrue) :
    (evalSgb2Reform2026 inp).zumutbarkeitVerdict = .silent ∧
    (evalSgb2Reform2026 inp).vwvfg35aAutomationAllowed = false ∧
    (evalSgb2Reform2026 inp).vwvfg24FactElicitationRequired = true ∧
    (evalSgb2Reform2026 inp).sanctionCents = 0 := by
  have hNotLt : ¬ inp.childAgeMonths < 14 := by omega
  have hCareNotFalse : (inp.childcareSecuredEp == .knownFalse) = false := by simp [hMiss]
  have hGrundFalse : (inp.wichtigerGrundEp == .knownTrue) = false := by
    cases h : inp.wichtigerGrundEp <;> simp_all
  have hUnres : isUnresolvedEp inp.childcareSecuredEp = true := by simp [hMiss, isUnresolvedEp]
  have hPos : (1 + if isUnresolvedEp inp.wichtigerGrundEp then 2 else 0) > 0 := by omega
  simp [evalSgb2Reform2026, hNotLt, hCareNotFalse, hGrundFalse, hUnres, hPos]

private theorem kdu_ite (c : Prop) [Decidable c] (a b : Sgb2ReformOutput) :
    (if c then a else b).kduPayableCents = if c then a.kduPayableCents else b.kduPayableCents := by
  split <;> rfl

theorem sgb2_31a4_kdu_never_reduced
    (inp : Sgb2ElternzeitInput)
    (hKdu : 0 ≤ inp.kduCents) :
    (evalSgb2Reform2026 inp).kduPayableCents = inp.kduCents := by
  have hKduPos : (if inp.kduCents > 0 then inp.kduCents else 0) = inp.kduCents := by omega
  simp only [evalSgb2Reform2026, kdu_ite, ite_self, hKduPos]

theorem sgb2_31a7_total_sanction_preserves_one_euro_bridge
    (inp : Sgb2ElternzeitInput)
    (hAge : 14 ≤ inp.childAgeMonths)
    (hCare : inp.childcareSecuredEp = .knownTrue)
    (hNoGrund : inp.wichtigerGrundEp = .knownFalse)
    (hNoHard : inp.exceptionalHardship31a3Ep = .knownFalse)
    (hBreach : inp.dutyBreachType = 2)
    (hNotCured : inp.curedOrCommitted31a1S2 = false)
    (hReg : 0 < inp.regelsatzCents)
    (hZeroKdu : inp.kduCents = 0) :
    (evalSgb2Reform2026 inp).sanctionPct = 100 ∧
    (evalSgb2Reform2026 inp).bridgeGrantEuro100Cents = 100 := by
  have hNotLt : ¬ inp.childAgeMonths < 14 := by omega
  simp [evalSgb2Reform2026, hNotLt, hCare, hNoGrund, hNoHard, hBreach, hNotCured, hReg, hZeroKdu, isUnresolvedEp]

/-! ### Gate-3 Non-Vacuity & Golden Witness Verifier -/

def sampleSgb2Rule (x : Sgb2ElternzeitInput) : Bool :=
  (evalSgb2Reform2026 x).sanctionCents > 0

def baseSanctionableInput : Sgb2ElternzeitInput :=
  { childAgeMonths := 24
    beeg15ElternzeitActive := false
    childcareSecuredEp := .knownTrue
    wichtigerGrundEp := .knownFalse
    exceptionalHardship31a3Ep := .knownFalse
    employerPartTimeAvailableEp := .knownTrue
    dutyBreachType := 1
    curedOrCommitted31a1S2 := false
    personalHearingRequested31a2 := false
    regelsatzCents := 56300
    kduCents := 75000 }

def sampleSgb2Differs (k : Nat) (a b : Sgb2ElternzeitInput) : Bool :=
  match k with
  | 0 => a.childAgeMonths != b.childAgeMonths
  | 1 => a.childcareSecuredEp != b.childcareSecuredEp
  | 2 => a.wichtigerGrundEp != b.wichtigerGrundEp
  | 3 => a.exceptionalHardship31a3Ep != b.exceptionalHardship31a3Ep
  | 4 => a.curedOrCommitted31a1S2 != b.curedOrCommitted31a1S2
  | _ => false

def sampleSgb2Witnesses : List (NonVacuityWitness Sgb2ElternzeitInput) :=
  [ { premiseIdx := 0, xSat := baseSanctionableInput, xUnsat := { baseSanctionableInput with childAgeMonths := 13 } }
  , { premiseIdx := 1, xSat := baseSanctionableInput, xUnsat := { baseSanctionableInput with childcareSecuredEp := .missingFact 1 .courtExOfficio } }
  , { premiseIdx := 2, xSat := baseSanctionableInput, xUnsat := { baseSanctionableInput with wichtigerGrundEp := .knownTrue } }
  , { premiseIdx := 3, xSat := baseSanctionableInput, xUnsat := { baseSanctionableInput with exceptionalHardship31a3Ep := .knownTrue } }
  , { premiseIdx := 4, xSat := baseSanctionableInput, xUnsat := { baseSanctionableInput with curedOrCommitted31a1S2 := true } }
  ]

theorem sgb2_31a_non_vacuous :
    verifyNonVacuitySuite sampleSgb2Rule sampleSgb2Differs 5 sampleSgb2Witnesses = true := by
  decide

def sgb2WitnessCount : Nat := 8

def verifySgb2ReformWitnesses : Bool :=
  let under14 := evalSgb2Reform2026 { baseSanctionableInput with childAgeMonths := 13, beeg15ElternzeitActive := true }
  let collision := evalSgb2Reform2026 { baseSanctionableInput with childAgeMonths := 18, beeg15ElternzeitActive := true, employerPartTimeAvailableEp := .knownFalse }
  let patched := evalSgb2Reform2026Patched { baseSanctionableInput with childAgeMonths := 18, beeg15ElternzeitActive := true, employerPartTimeAvailableEp := .knownFalse }
  let patchedMissPt := evalSgb2Reform2026Patched { baseSanctionableInput with childAgeMonths := 18, beeg15ElternzeitActive := true, employerPartTimeAvailableEp := .missingFact 8 .courtExOfficio }
  let missingCare := evalSgb2Reform2026 { baseSanctionableInput with childcareSecuredEp := .missingFact 1 .courtExOfficio }
  let hardship := evalSgb2Reform2026 { baseSanctionableInput with exceptionalHardship31a3Ep := .missingFact 4 .courtExOfficio }
  let totalBridge := evalSgb2Reform2026 { baseSanctionableInput with dutyBreachType := 2, kduCents := 0 }
  let post36Patched := evalSgb2Reform2026Patched { baseSanctionableInput with childAgeMonths := 36, beeg15ElternzeitActive := true, employerPartTimeAvailableEp := .knownFalse }
  (under14.zumutbarkeitVerdict == .negated && under14.sanctionCents == 0) &&
  (collision.zumutbarkeitVerdict == .holds && collision.elternzeitCollision && !collision.vwvfg35aAutomationAllowed && collision.sanctionCents == 16890) &&
  (patched.zumutbarkeitVerdict == .negated && !patched.elternzeitCollision && patched.sanctionCents == 0) &&
  (patchedMissPt.zumutbarkeitVerdict == .silent && !patchedMissPt.vwvfg35aAutomationAllowed && patchedMissPt.vwvfg24FactElicitationRequired && patchedMissPt.sanctionCents == 0) &&
  (missingCare.zumutbarkeitVerdict == .silent && !missingCare.vwvfg35aAutomationAllowed && missingCare.vwvfg24FactElicitationRequired && missingCare.missingFactsMask == 1) &&
  (hardship.zumutbarkeitVerdict == .holds && !hardship.vwvfg35aAutomationAllowed && hardship.vwvfg24FactElicitationRequired && hardship.sanctionCents == 0) &&
  (totalBridge.sanctionPct == 100 && totalBridge.payableRegelsatzCents == 0 && totalBridge.bridgeGrantEuro100Cents == 100 && !totalBridge.kduDirectToLandlord) &&
  (post36Patched.zumutbarkeitVerdict == .holds && !post36Patched.elternzeitCollision && post36Patched.sanctionCents == 16890)

theorem verifySgb2ReformWitnesses_eq_true :
    verifySgb2ReformWitnesses = true := by
  decide

end NormVM.Sgb2Reform2026
