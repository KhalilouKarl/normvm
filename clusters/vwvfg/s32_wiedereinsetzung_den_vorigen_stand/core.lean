import NormVM.DeonticCore

-- VwVfG § 32 Abs. 1 (Wiedereinsetzung in den vorigen Stand): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS32

open NormVM.DeonticCore

/-- Conditions of VwVfG § 32 Abs. 1 Satz 1 as Boolean facts about one request. -/
structure Section32Facts where
  /-- Trigger: jemand war verhindert, eine gesetzliche Frist einzuhalten. -/
  preventedFromDeadline : Bool
  /-- Satz 1: die Verhinderung erfolgte ohne Verschulden. -/
  withoutFault : Bool
  /-- Satz 1: Wiedereinsetzung wird auf Antrag begehrt. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no statutory deadline was prevented from being met;
    Holds only when the prevention occurred without fault and reinstatement is sought on application;
    otherwise Negated. -/
def section32Verdict (f : Section32Facts) : StatutoryVerdict :=
  if f.preventedFromDeadline then
    (if f.withoutFault && f.onApplication then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No prevention from meeting a statutory deadline: § 32 Abs. 1 is not engaged. -/
def factsSilent : Section32Facts :=
  { preventedFromDeadline := false, withoutFault := false, onApplication := false }

/-- Prevention without fault, reinstatement sought on application (all conditions met). -/
def factsHolds : Section32Facts :=
  { preventedFromDeadline := true, withoutFault := true, onApplication := true }

/-- Same as factsHolds, but reinstatement is not sought on application. -/
def factsNoApplication : Section32Facts :=
  { preventedFromDeadline := true, withoutFault := true, onApplication := false }

/-- Prevention with several conditions failing (fault present, no application). -/
def factsMultiFail : Section32Facts :=
  { preventedFromDeadline := true, withoutFault := false, onApplication := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section32Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section32Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section32Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section32Verdict factsHolds = StatutoryVerdict.holds ∧
    section32Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.holds) :
    f.preventedFromDeadline = true ∧ f.withoutFault = true ∧ f.onApplication = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no statutory deadline was prevented from being met. -/
theorem silent_requires_no_prevention (f : Section32Facts)
    (h : section32Verdict f = StatutoryVerdict.silent) :
    f.preventedFromDeadline = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS32
