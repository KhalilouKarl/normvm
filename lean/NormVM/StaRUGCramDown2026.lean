-- SPDX-License-Identifier: EUPL-1.2
-- SPDX-FileCopyrightText: 2026 Khalil Ounzarni (NormVM Contributors)

import NormVM.NormIR

namespace NormVM.StaRUG2026

open NormVM.Kernel

/-- Five statutory creditor & equity class archetypes in German StaRUG / InsO plans. -/
inductive ClassRole where
  | SeniorBank
  | TradeCreditors
  | TaxOfficeAO222
  | SocialSecuritySGB4_76
  | EquityHolders
  deriving DecidableEq, Repr

/-- Per-class restructuring plan parameters expressed strictly in exact Euro-Cents & counts. -/
structure ClassPlanState where
  role                      : ClassRole
  rank                      : Nat
  claimCents                : Int
  liquidationPayoutCents    : Int
  planPayoutCents           : Int
  yesVotes                  : Nat
  totalVotes                : Nat
  yesHeads                  : Nat
  totalHeads                : Nat
  newValueContributionCents : Int
  maturityDeferralMonths    : Nat
  isWithheldTrustTax        : Bool
  sgb76HardshipAndSafe      : Bool
  indispensable5yCovenant   : Bool
  sachgerechtEqualRank      : Bool
  deriving DecidableEq, Repr

structure CramDownEvalResult where
  approved                 : Bool
  unanimous                : Bool
  cramDownApplied          : Bool
  acceptingGroups          : Nat
  totalGroups              : Nat
  ao222Ok                  : Bool
  sgb76Ok                  : Bool
  noWorseOffOk             : Bool
  groupMajorityOk          : Bool
  nonEquityAcceptOk        : Bool
  absolutePriorityOk       : Bool
  totalLiquidationCents    : Int
  totalPlanPayoutCents     : Int
  deriving DecidableEq, Repr

/-- StaRUG § 25 Abs. 1: >= 3/4 (75%) sum-of-claims voting rights in each class. -/
def starugGroupAccepts (c : ClassPlanState) : Bool :=
  (c.totalVotes > 0) && (c.yesVotes * 4 >= c.totalVotes * 3)

/-- InsO § 244 Abs. 1 & 3: creditor classes need strict > 50% headcount AND sum;
    equity class (Abs. 3) needs strict > 50% of participation sum. -/
def insoGroupAccepts (c : ClassPlanState) : Bool :=
  if c.role == .EquityHolders then
    (c.totalVotes > 0) && (c.yesVotes * 2 > c.totalVotes)
  else
    (c.totalHeads > 0) && (c.totalVotes > 0) &&
    (c.yesHeads * 2 > c.totalHeads) && (c.yesVotes * 2 > c.totalVotes)

/-- AO § 222 S. 3-4: withheld trust/deduction tax claims cannot be deferred or cut. -/
def ao222DeferralPermitted (c : ClassPlanState) : Bool :=
  if c.role == .TaxOfficeAO222 && c.isWithheldTrustTax then
    (c.maturityDeferralMonths == 0) && (c.planPayoutCents >= c.claimCents)
  else
    true

/-- SGB IV § 76 Abs. 2 S. 1 Nr. 1: deferral/reduction requires substantial hardship & non-jeopardy. -/
def sgb76DeferralPermitted (c : ClassPlanState) : Bool :=
  if c.role == .SocialSecuritySGB4_76 && (c.maturityDeferralMonths > 0 || c.planPayoutCents < c.claimCents) then
    c.sgb76HardshipAndSafe
  else
    true

/-- Schlechterstellungsverbot (§ 26(1) Nr. 1 StaRUG / § 245(1) Nr. 1 InsO). -/
def classNotWorseOff (c : ClassPlanState) : Bool :=
  c.planPayoutCents >= c.liquidationPayoutCents

def hasNonSubordinatedAccepting (acceptFn : ClassPlanState → Bool) (classes : List ClassPlanState) : Bool :=
  classes.any (fun c => acceptFn c && (c.role != .EquityHolders))

def anyCreditorOverPaid (classes : List ClassPlanState) : Bool :=
  classes.any (fun c => (c.role != .EquityHolders) && (c.planPayoutCents > c.claimCents))

def totalRankVotes (classes : List ClassPlanState) (targetRank : Nat) : Nat :=
  classes.foldl (fun acc c => if (c.role != .EquityHolders) && (c.rank == targetRank) then acc + c.totalVotes else acc) 0

def starugDissenterAprOk (classes : List ClassPlanState) (d : ClassPlanState) : Bool :=
  let noOver := !anyCreditorOverPaid classes
  if d.role == .EquityHolders then
    let eqFair := classes.all fun e =>
      if (e.role == .EquityHolders) && (e.rank == d.rank) then
        (e.planPayoutCents <= e.newValueContributionCents) || e.indispensable5yCovenant
      else
        true
    noOver && eqFair
  else
    let minorImpairment := (d.planPayoutCents >= d.claimCents) && (d.maturityDeferralMonths <= 18)
    let juniorOk := classes.all fun j =>
      if j.rank > d.rank then
        if j.planPayoutCents <= j.newValueContributionCents then true
        else if (j.role == .EquityHolders) && j.indispensable5yCovenant then true
        else minorImpairment
      else
        true
    let rankVotes := totalRankVotes classes d.rank
    let equalOk := classes.all fun e =>
      if (e.role != .EquityHolders) && (e.rank == d.rank) && (d.claimCents > 0) && (e.claimCents > 0) then
        if e.planPayoutCents * d.claimCents <= d.planPayoutCents * e.claimCents then
          true
        else
          e.sachgerechtEqualRank && d.sachgerechtEqualRank && (d.totalVotes * 2 <= rankVotes)
      else
        true
    noOver && juniorOk && equalOk

def insoDissenterAprOk (classes : List ClassPlanState) (d : ClassPlanState) : Bool :=
  let noOver := !anyCreditorOverPaid classes
  if d.role == .EquityHolders then
    true
  else
    let juniorOk := classes.all fun j =>
      if j.rank > d.rank then
        (j.planPayoutCents <= j.newValueContributionCents) ||
          ((j.role == .EquityHolders) && j.indispensable5yCovenant)
      else
        true
    let equalOk := classes.all fun e =>
      if (e.role != .EquityHolders) && (e.rank == d.rank) && (d.claimCents > 0) && (e.claimCents > 0) then
        e.planPayoutCents * d.claimCents <= d.planPayoutCents * e.claimCents
      else
        true
    noOver && juniorOk && equalOk

/-- Evaluates StaRUG §§ 25-28 + AO § 222 + SGB IV § 76 cram-down legality. -/
def evalStarugCramDown (classes : List ClassPlanState) : CramDownEvalResult :=
  let n := classes.length
  let acceptCount := (classes.filter starugGroupAccepts).length
  let aoOk := classes.all ao222DeferralPermitted
  let sgbOk := classes.all sgb76DeferralPermitted
  let worseOk := classes.all (fun c => starugGroupAccepts c || classNotWorseOff c)
  let nonEqOk := (n > 0) && hasNonSubordinatedAccepting starugGroupAccepts classes
  let majOk :=
    if n == 0 then false
    else if n == 2 then acceptCount >= 1
    else acceptCount * 2 > n
  let aprOk := classes.all (fun d => starugGroupAccepts d || starugDissenterAprOk classes d)
  let unan := (n > 0) && classes.all starugGroupAccepts
  let cramOk := (n > 0) && worseOk && majOk && nonEqOk && aprOk
  let app := aoOk && sgbOk && (unan || cramOk)
  let liqSum := classes.foldl (fun acc c => acc + c.liquidationPayoutCents) 0
  let planSum := classes.foldl (fun acc c => acc + c.planPayoutCents) 0
  { approved := app
    unanimous := unan
    cramDownApplied := app && !unan
    acceptingGroups := acceptCount
    totalGroups := n
    ao222Ok := aoOk
    sgb76Ok := sgbOk
    noWorseOffOk := worseOk
    groupMajorityOk := majOk
    nonEquityAcceptOk := nonEqOk
    absolutePriorityOk := aprOk
    totalLiquidationCents := liqSum
    totalPlanPayoutCents := planSum }

/-- Evaluates InsO §§ 244-245 Obstruktionsverbot cram-down legality. -/
def evalInso245CramDown (classes : List ClassPlanState) : CramDownEvalResult :=
  let n := classes.length
  let acceptCount := (classes.filter insoGroupAccepts).length
  let aoOk := classes.all ao222DeferralPermitted
  let sgbOk := classes.all sgb76DeferralPermitted
  let worseOk := classes.all (fun c => insoGroupAccepts c || classNotWorseOff c)
  let nonEqOk := (n > 0) && hasNonSubordinatedAccepting insoGroupAccepts classes
  let majOk := (n > 0) && (acceptCount * 2 > n)
  let aprOk := classes.all (fun d => insoGroupAccepts d || insoDissenterAprOk classes d)
  let unan := (n > 0) && (acceptCount == n)
  let cramOk := (n > 0) && worseOk && majOk && aprOk
  let app := aoOk && sgbOk && (unan || cramOk)
  let liqSum := classes.foldl (fun acc c => acc + c.liquidationPayoutCents) 0
  let planSum := classes.foldl (fun acc c => acc + c.planPayoutCents) 0
  { approved := app
    unanimous := unan
    cramDownApplied := app && !unan
    acceptingGroups := acceptCount
    totalGroups := n
    ao222Ok := aoOk
    sgb76Ok := sgbOk
    noWorseOffOk := worseOk
    groupMajorityOk := majOk
    nonEquityAcceptOk := nonEqOk
    absolutePriorityOk := aprOk
    totalLiquidationCents := liqSum
    totalPlanPayoutCents := planSum }

/-- Composes NormIR Theorem 2 (`verifyFarkasCert`) to certify Schlechterstellungsverbot
    uniformly across uncertain going-concern vs liquidation valuation polytopes. -/
def verifyCramDownFarkasRobust
    (A : List (List Int)) (b c lam : List Int) (K tau : Int) : Bool :=
  verifyFarkasCert A b c lam K tau

/-! ### Formal Theorems Proved in Lean 4 -/

theorem starug_75pct_exact_boundary (c : ClassPlanState) (hTot : c.totalVotes = 10000) :
    ((c.yesVotes = 7499 → starugGroupAccepts c = false) ∧
     (c.yesVotes = 7500 → starugGroupAccepts c = true)) := by
  constructor <;> intro hy <;> simp [starugGroupAccepts, hTot, hy]

theorem ao222_blocks_withheld_tax_deferral (c : ClassPlanState)
    (hRole : c.role = .TaxOfficeAO222)
    (hTrust : c.isWithheldTrustTax = true)
    (hDef : c.maturityDeferralMonths > 0) :
    ao222DeferralPermitted c = false := by
  simp [ao222DeferralPermitted, hRole, hTrust]
  omega

theorem starug_equity_only_cannot_cramdown
    (classes : List ClassPlanState)
    (hEq : ∀ c ∈ classes, starugGroupAccepts c = true → c.role = .EquityHolders) :
    hasNonSubordinatedAccepting starugGroupAccepts classes = false := by
  unfold hasNonSubordinatedAccepting
  rw [List.any_eq_false]
  intro c hc
  by_cases ha : starugGroupAccepts c = true
  · have hrole := hEq c hc ha
    simp [ha, hrole]
  · simp [ha]

theorem starug_cramdown_preserves_schlechterstellungsverbot
    (classes : List ClassPlanState)
    (hApp : (evalStarugCramDown classes).approved = true) :
    ∀ d ∈ classes, starugGroupAccepts d = false → d.planPayoutCents >= d.liquidationPayoutCents := by
  unfold evalStarugCramDown at hApp
  simp only [Bool.and_eq_true, Bool.or_eq_true] at hApp
  rcases hApp with ⟨⟨_, _⟩, hDisj⟩
  intro d hd hNotAcc
  cases hDisj with
  | inl hUnan =>
      simp only [Bool.and_eq_true, List.all_eq_true] at hUnan
      have hT := hUnan.2 d hd
      rw [hT] at hNotAcc
      cases hNotAcc
  | inr hCram =>
      simp only [Bool.and_eq_true] at hCram
      have hWorse : (classes.all fun c => starugGroupAccepts c || classNotWorseOff c) = true := hCram.1.1.1.2
      rw [List.all_eq_true] at hWorse
      have hdW := hWorse d hd
      simp [hNotAcc, classNotWorseOff] at hdW
      exact hdW

theorem starug_positive_sum_dominates_liquidation_lex
    (planNegNet liqNegNet procPlan procLiq : BitVec 128)
    (hStrictlyHigherNetValue : BitVec.slt planNegNet liqNegNet) :
    lexDominates
      { crim := 0#128, pers := 0#128, negNetValue := planNegNet, proc := procPlan }
      { crim := 0#128, pers := 0#128, negNetValue := liqNegNet, proc := procLiq } = true := by
  unfold lexDominates
  simp [hStrictlyHigherNetValue]

/-! ### Concrete 5-Party Witness Checked by `decide` -/

def sample5PartyPositiveSumPlan : List ClassPlanState :=
  [ { role := .SeniorBank, rank := 0, claimCents := 50000000, liquidationPayoutCents := 2000000,
      planPayoutCents := 38000000, yesVotes := 8000, totalVotes := 10000, yesHeads := 2, totalHeads := 2,
      newValueContributionCents := 0, maturityDeferralMonths := 0, isWithheldTrustTax := false,
      sgb76HardshipAndSafe := false, indispensable5yCovenant := false, sachgerechtEqualRank := false }
  , { role := .TradeCreditors, rank := 1, claimCents := 30000000, liquidationPayoutCents := 1200000,
      planPayoutCents := 9000000, yesVotes := 7600, totalVotes := 10000, yesHeads := 15, totalHeads := 20,
      newValueContributionCents := 0, maturityDeferralMonths := 6, isWithheldTrustTax := false,
      sgb76HardshipAndSafe := false, indispensable5yCovenant := false, sachgerechtEqualRank := true }
  , { role := .TaxOfficeAO222, rank := 1, claimCents := 10000000, liquidationPayoutCents := 400000,
      planPayoutCents := 3000000, yesVotes := 0, totalVotes := 10000, yesHeads := 0, totalHeads := 1,
      newValueContributionCents := 0, maturityDeferralMonths := 0, isWithheldTrustTax := false,
      sgb76HardshipAndSafe := false, indispensable5yCovenant := false, sachgerechtEqualRank := true }
  , { role := .SocialSecuritySGB4_76, rank := 1, claimCents := 5000000, liquidationPayoutCents := 200000,
      planPayoutCents := 1500000, yesVotes := 8000, totalVotes := 10000, yesHeads := 1, totalHeads := 1,
      newValueContributionCents := 0, maturityDeferralMonths := 6, isWithheldTrustTax := false,
      sgb76HardshipAndSafe := true, indispensable5yCovenant := false, sachgerechtEqualRank := true }
  , { role := .EquityHolders, rank := 2, claimCents := 5000000, liquidationPayoutCents := 0,
      planPayoutCents := 500000, yesVotes := 0, totalVotes := 10000, yesHeads := 0, totalHeads := 2,
      newValueContributionCents := 1000000, maturityDeferralMonths := 0, isWithheldTrustTax := false,
      sgb76HardshipAndSafe := false, indispensable5yCovenant := true, sachgerechtEqualRank := false }
  ]

theorem sample5Party_starug_cramdown_approved :
    (evalStarugCramDown sample5PartyPositiveSumPlan).approved = true ∧
    (evalStarugCramDown sample5PartyPositiveSumPlan).cramDownApplied = true := by
  decide

theorem sample5Party_starug_vs_liq_lex_dominates :
    let res := evalStarugCramDown sample5PartyPositiveSumPlan
    lexDominates
      { crim := 0#128, pers := 0#128, negNetValue := BitVec.ofInt 128 (-res.totalPlanPayoutCents), proc := 10#128 }
      { crim := 0#128, pers := 0#128, negNetValue := BitVec.ofInt 128 (-res.totalLiquidationCents), proc := 0#128 } = true := by
  decide

end NormVM.StaRUG2026
