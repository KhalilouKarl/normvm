import NormVM.DeonticCore

-- ZPO § 721 Abs. 1 (Räumungsfrist bei Räumung von Wohnraum): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS721

open NormVM.DeonticCore

/-- Conditions of ZPO § 721 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one judgment. -/
structure Section721Facts where
  /-- Trigger: auf Räumung von Wohnraum wird erkannt. -/
  housingEvictionOrdered : Bool
  /-- Satz 1 und 2: Räumungsfrist auf Antrag (vor dem Schluss der mündlichen Verhandlung gestellt) oder von Amts wegen. -/
  antragOrAmtswegen : Bool
  /-- Satz 1: die Räumungsfrist ist den Umständen nach angemessen. -/
  reasonableUnderCircumstances : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no eviction from residential housing is ordered;
    Holds only when the route to a grace period is open and the grace period is reasonable;
    otherwise Negated. -/
def section721Verdict (f : Section721Facts) : StatutoryVerdict :=
  if f.housingEvictionOrdered then
    (if f.antragOrAmtswegen && f.reasonableUnderCircumstances
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No eviction from residential housing: § 721 Abs. 1 is not engaged. -/
def factsSilent : Section721Facts :=
  { housingEvictionOrdered := false, antragOrAmtswegen := false,
    reasonableUnderCircumstances := false }

/-- Eviction from housing ordered, route open and grace period reasonable (all conditions met). -/
def factsHolds : Section721Facts :=
  { housingEvictionOrdered := true, antragOrAmtswegen := true,
    reasonableUnderCircumstances := true }

/-- Same as factsHolds, but neither the timely application nor ex officio consideration applies. -/
def factsNoRoute : Section721Facts :=
  { housingEvictionOrdered := true, antragOrAmtswegen := false,
    reasonableUnderCircumstances := true }

/-- Eviction from housing ordered with several conditions failing. -/
def factsMultiFail : Section721Facts :=
  { housingEvictionOrdered := true, antragOrAmtswegen := false,
    reasonableUnderCircumstances := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section721Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section721Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section721Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the route condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section721Verdict factsHolds = StatutoryVerdict.holds ∧
    section721Verdict factsNoRoute = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section721Facts)
    (h : section721Verdict f = StatutoryVerdict.holds) :
    f.housingEvictionOrdered = true ∧ f.antragOrAmtswegen = true ∧
    f.reasonableUnderCircumstances = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no eviction from residential housing is ordered. -/
theorem silent_requires_housing_eviction (f : Section721Facts)
    (h : section721Verdict f = StatutoryVerdict.silent) :
    f.housingEvictionOrdered = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS721
