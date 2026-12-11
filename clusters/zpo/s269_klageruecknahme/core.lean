import NormVM.DeonticCore

-- ZPO § 269 Abs. 3 Satz 2 (Kostentragung des Klägers bei Klagerücknahme): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS269

open NormVM.DeonticCore

/-- Conditions of ZPO § 269 Abs. 3 Satz 2 as Boolean facts about one action. -/
structure Section269Facts where
  /-- Trigger: die Klage wird zurückgenommen (Abs. 3 Satz 1). -/
  claimWithdrawn : Bool
  /-- Satz 2: über die Kosten ist bereits rechtskräftig erkannt. -/
  costsAlreadyFinal : Bool
  /-- Satz 2: die Kosten sind dem Beklagten aus einem anderen Grund aufzuerlegen. -/
  costsImposedOnDefendantOtherGround : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the action is not withdrawn;
    Holds only when neither exception of Satz 2 applies;
    otherwise Negated. -/
def section269Verdict (f : Section269Facts) : StatutoryVerdict :=
  if f.claimWithdrawn then
    (if !f.costsAlreadyFinal && !f.costsImposedOnDefendantOtherGround
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No withdrawal: § 269 Abs. 3 Satz 2 is not engaged. -/
def factsSilent : Section269Facts :=
  { claimWithdrawn := false, costsAlreadyFinal := false,
    costsImposedOnDefendantOtherGround := false }

/-- Withdrawal, no final cost decision, no cost shift on another ground. -/
def factsHolds : Section269Facts :=
  { claimWithdrawn := true, costsAlreadyFinal := false,
    costsImposedOnDefendantOtherGround := false }

/-- Same as factsHolds, but costs were already decided by a final judgment. -/
def factsCostsFinal : Section269Facts :=
  { claimWithdrawn := true, costsAlreadyFinal := true,
    costsImposedOnDefendantOtherGround := false }

/-- Withdrawal with both exceptions present. -/
def factsMultiFail : Section269Facts :=
  { claimWithdrawn := true, costsAlreadyFinal := true,
    costsImposedOnDefendantOtherGround := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section269Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section269Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section269Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the final-judgment condition from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section269Verdict factsHolds = StatutoryVerdict.holds ∧
    section269Verdict factsCostsFinal = StatutoryVerdict.negated := by
  decide

/-- Holds forces the withdrawal and the absence of both Satz 2 exceptions. -/
theorem holds_requires_all_elements (f : Section269Facts)
    (h : section269Verdict f = StatutoryVerdict.holds) :
    f.claimWithdrawn = true ∧ f.costsAlreadyFinal = false ∧
    f.costsImposedOnDefendantOtherGround = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the action is not withdrawn. -/
theorem silent_requires_no_withdrawal (f : Section269Facts)
    (h : section269Verdict f = StatutoryVerdict.silent) :
    f.claimWithdrawn = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS269
