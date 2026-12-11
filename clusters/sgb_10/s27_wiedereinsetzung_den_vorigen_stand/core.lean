import NormVM.DeonticCore

-- SGB 10 § 27 Abs. 1 Satz 1 (Wiedereinsetzung in den vorigen Stand): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb10S27

open NormVM.DeonticCore

/-- Conditions of SGB 10 § 27 Abs. 1 Satz 1 as Boolean facts about one request. -/
structure Section27Facts where
  /-- Trigger: jemand war verhindert, eine gesetzliche Frist einzuhalten. -/
  preventedFromDeadline : Bool
  /-- Die Verhinderung erfolgte ohne Verschulden. -/
  withoutFault : Bool
  /-- Die Wiedereinsetzung wird auf Antrag begehrt. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person was not prevented from observing a deadline;
    Holds only when the prevention occurred without fault and the reinstatement is requested
    on application; otherwise Negated. -/
def section27Verdict (f : Section27Facts) : StatutoryVerdict :=
  if f.preventedFromDeadline then
    (if f.withoutFault && f.onApplication then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No prevention from observing a deadline: Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section27Facts :=
  { preventedFromDeadline := false, withoutFault := false, onApplication := false }

/-- Prevention without fault, requested on application (all conditions met). -/
def factsHolds : Section27Facts :=
  { preventedFromDeadline := true, withoutFault := true, onApplication := true }

/-- Same as factsHolds, but the reinstatement is not requested on application. -/
def factsNoApplication : Section27Facts :=
  { preventedFromDeadline := true, withoutFault := true, onApplication := false }

/-- Prevention, but both other conditions fail. -/
def factsMultiFail : Section27Facts :=
  { preventedFromDeadline := true, withoutFault := false, onApplication := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section27Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section27Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section27Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section27Verdict factsHolds = StatutoryVerdict.holds ∧
    section27Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section27Facts)
    (h : section27Verdict f = StatutoryVerdict.holds) :
    f.preventedFromDeadline = true ∧ f.withoutFault = true ∧ f.onApplication = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the person was not prevented from observing a deadline. -/
theorem silent_requires_no_prevention (f : Section27Facts)
    (h : section27Verdict f = StatutoryVerdict.silent) :
    f.preventedFromDeadline = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.Sgb10S27
