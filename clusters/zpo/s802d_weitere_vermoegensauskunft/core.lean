import NormVM.DeonticCore

-- ZPO § 802d Abs. 1 Satz 1 (weitere Vermögensauskunft des Schuldners): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS802d

open NormVM.DeonticCore

/-- Conditions of ZPO § 802d Abs. 1 Satz 1 as Boolean facts about one further request. -/
structure Section802dFacts where
  /-- Trigger: eine Vermögensauskunft nach § 802c oder § 284 AO ist abgegeben worden. -/
  priorDisclosureMade : Bool
  /-- Satz 1: die weitere Vermögensauskunft wird innerhalb von zwei Jahren nach Abgabe verlangt. -/
  withinTwoYears : Bool
  /-- Satz 1: ein Gläubiger macht Tatsachen glaubhaft, die auf eine wesentliche Veränderung schließen lassen. -/
  creditorShowsMaterialChange : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no prior disclosure exists; Holds when the disclosure
    exists, the two-year window applies and no creditor showing of a material change is made;
    otherwise Negated. -/
def section802dVerdict (f : Section802dFacts) : StatutoryVerdict :=
  if f.priorDisclosureMade then
    (if f.withinTwoYears && !f.creditorShowsMaterialChange
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No prior disclosure: § 802d Abs. 1 is not engaged. -/
def factsSilent : Section802dFacts :=
  { priorDisclosureMade := false, withinTwoYears := false, creditorShowsMaterialChange := false }

/-- Prior disclosure, two-year window applies, no material-change showing (all conditions met). -/
def factsHolds : Section802dFacts :=
  { priorDisclosureMade := true, withinTwoYears := true, creditorShowsMaterialChange := false }

/-- Same as factsHolds, but the creditor makes credible facts indicating a material change. -/
def factsMaterialChange : Section802dFacts :=
  { priorDisclosureMade := true, withinTwoYears := true, creditorShowsMaterialChange := true }

/-- Prior disclosure, but the request falls outside the two-year window and no material change
    is shown. -/
def factsOutsideWindow : Section802dFacts :=
  { priorDisclosureMade := true, withinTwoYears := false, creditorShowsMaterialChange := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section802dVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section802dVerdict factsOutsideWindow = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section802dVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the creditor's material-change showing from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section802dVerdict factsHolds = StatutoryVerdict.holds ∧
    section802dVerdict factsMaterialChange = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the two-year window, and the absence of a material-change showing. -/
theorem holds_requires_all_elements (f : Section802dFacts)
    (h : section802dVerdict f = StatutoryVerdict.holds) :
    f.priorDisclosureMade = true ∧ f.withinTwoYears = true ∧
    f.creditorShowsMaterialChange = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no prior disclosure exists. -/
theorem silent_requires_no_prior_disclosure (f : Section802dFacts)
    (h : section802dVerdict f = StatutoryVerdict.silent) :
    f.priorDisclosureMade = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS802d
