import NormVM.DeonticCore

-- FamFG § 30 Abs. 5 Satz 1 (Vernehmung per Bild- und Tonübertragung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS30

open NormVM.DeonticCore

/-- Conditions of FamFG § 30 Abs. 5 Satz 1 as Boolean facts about one hearing request. -/
structure Section30Facts where
  /-- Trigger: die Vernehmung betrifft einen Zeugen oder einen Sachverständigen. -/
  witnessOrExpertHearing : Bool
  /-- Satz 1: in geeigneten Fällen. -/
  suitableCase : Bool
  /-- Satz 1: soweit ausreichende Kapazitäten zur Verfügung stehen. -/
  sufficientCapacity : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the hearing does not concern a witness or expert;
    Holds only when both conditions of Satz 1 hold; otherwise Negated. -/
def section30Verdict (f : Section30Facts) : StatutoryVerdict :=
  if f.witnessOrExpertHearing then
    (if f.suitableCase && f.sufficientCapacity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Hearing not concerning a witness or expert: Abs. 5 Satz 1 is not engaged. -/
def factsSilent : Section30Facts :=
  { witnessOrExpertHearing := false, suitableCase := false, sufficientCapacity := false }

/-- Witness hearing in a suitable case with sufficient capacity (all conditions met). -/
def factsHolds : Section30Facts :=
  { witnessOrExpertHearing := true, suitableCase := true, sufficientCapacity := true }

/-- Same as factsHolds, but the case is not suitable. -/
def factsNotSuitable : Section30Facts :=
  { witnessOrExpertHearing := true, suitableCase := false, sufficientCapacity := true }

/-- Same as factsHolds, but sufficient capacity is not available. -/
def factsNoCapacity : Section30Facts :=
  { witnessOrExpertHearing := true, suitableCase := true, sufficientCapacity := false }

/-- Witness hearing with both conditions failing. -/
def factsMultiFail : Section30Facts :=
  { witnessOrExpertHearing := true, suitableCase := false, sufficientCapacity := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section30Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section30Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section30Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the capacity condition from available to unavailable turns
    Holds into Negated. -/
theorem boundary_witness :
    section30Verdict factsHolds = StatutoryVerdict.holds ∧
    section30Verdict factsNoCapacity = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Satz 1. -/
theorem holds_requires_all_elements (f : Section30Facts)
    (h : section30Verdict f = StatutoryVerdict.holds) :
    f.witnessOrExpertHearing = true ∧ f.suitableCase = true ∧
    f.sufficientCapacity = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the hearing does not concern a witness or expert. -/
theorem silent_requires_no_trigger (f : Section30Facts)
    (h : section30Verdict f = StatutoryVerdict.silent) :
    f.witnessOrExpertHearing = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS30
