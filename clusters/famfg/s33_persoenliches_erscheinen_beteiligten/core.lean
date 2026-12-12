import NormVM.DeonticCore

-- FamFG § 33 Abs. 3 Satz 1 (Ordnungsgeld bei unentschuldigtem Ausbleiben im Termin): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS33

open NormVM.DeonticCore

/-- Conditions of FamFG § 33 Abs. 3 Satz 1 as Boolean facts about one party. -/
structure Section33Facts where
  /-- Trigger: der Beteiligte bleibt im Termin aus. -/
  absentFromTermin : Bool
  /-- Satz 1: der ordnungsgemäß geladene Beteiligte. -/
  dulySummoned : Bool
  /-- Satz 1: das Ausbleiben ist unentschuldigt. -/
  unexcused : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the party does not remain absent from the hearing;
    Holds only when the party was duly summoned and the absence is unexcused;
    otherwise Negated. -/
def section33Verdict (f : Section33Facts) : StatutoryVerdict :=
  if f.absentFromTermin then
    (if f.dulySummoned && f.unexcused then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- The party appears at the hearing: § 33 Abs. 3 Satz 1 is not engaged. -/
def factsAppeared : Section33Facts :=
  { absentFromTermin := false, dulySummoned := true, unexcused := true }

/-- Party duly summoned, absent without excuse (all conditions met). -/
def factsHolds : Section33Facts :=
  { absentFromTermin := true, dulySummoned := true, unexcused := true }

/-- Same as factsHolds, but the party was not duly summoned. -/
def factsNotSummoned : Section33Facts :=
  { absentFromTermin := true, dulySummoned := false, unexcused := true }

/-- Party duly summoned, absent with a sufficient excuse. -/
def factsExcused : Section33Facts :=
  { absentFromTermin := true, dulySummoned := true, unexcused := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section33Verdict factsAppeared = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section33Verdict factsExcused = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section33Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the ordnungsgemäße Ladung from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section33Verdict factsHolds = StatutoryVerdict.holds ∧
    section33Verdict factsNotSummoned = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the ordnungsgemäße Ladung and the unentschuldigte Ausbleiben. -/
theorem holds_requires_all_elements (f : Section33Facts)
    (h : section33Verdict f = StatutoryVerdict.holds) :
    f.absentFromTermin = true ∧ f.dulySummoned = true ∧ f.unexcused = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the party does not remain absent from the hearing. -/
theorem silent_requires_no_absence (f : Section33Facts)
    (h : section33Verdict f = StatutoryVerdict.silent) :
    f.absentFromTermin = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS33
