import NormVM.DeonticCore

-- VwGO § 60 Abs. 1 (Wiedereinsetzung in den vorigen Stand): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS60

open NormVM.DeonticCore

/-- Conditions of VwGO § 60 Abs. 1 Satz 1 as Boolean facts about one request. -/
structure Section60Facts where
  /-- Trigger: jemand war verhindert, eine gesetzliche Frist einzuhalten. -/
  preventedFromDeadline : Bool
  /-- Satz 1: die Verhinderung erfolgte ohne Verschulden. -/
  withoutFault : Bool
  /-- Satz 1: Wiedereinsetzung wird auf Antrag begehrt. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no statutory deadline was missed through an obstacle;
    Holds only when the obstacle was without fault and reinstatement is sought on application;
    otherwise Negated. -/
def section60Verdict (f : Section60Facts) : StatutoryVerdict :=
  if f.preventedFromDeadline then
    (if f.withoutFault && f.onApplication then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No obstacle to a statutory deadline: § 60 Abs. 1 is not engaged. -/
def factsSilent : Section60Facts :=
  { preventedFromDeadline := false, withoutFault := false, onApplication := false }

/-- Obstacle without fault, reinstatement sought on application (all conditions met). -/
def factsHolds : Section60Facts :=
  { preventedFromDeadline := true, withoutFault := true, onApplication := true }

/-- Obstacle, but neither without fault nor on application (several conditions failing). -/
def factsMultiFail : Section60Facts :=
  { preventedFromDeadline := true, withoutFault := false, onApplication := false }

/-- Same as factsHolds, but reinstatement is not sought on application. -/
def factsNoApplication : Section60Facts :=
  { preventedFromDeadline := true, withoutFault := true, onApplication := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section60Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section60Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section60Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section60Verdict factsHolds = StatutoryVerdict.holds ∧
    section60Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section60Facts)
    (h : section60Verdict f = StatutoryVerdict.holds) :
    f.preventedFromDeadline = true ∧ f.withoutFault = true ∧ f.onApplication = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the obstacle trigger is absent. -/
theorem silent_requires_no_obstacle (f : Section60Facts)
    (h : section60Verdict f = StatutoryVerdict.silent) :
    f.preventedFromDeadline = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS60
