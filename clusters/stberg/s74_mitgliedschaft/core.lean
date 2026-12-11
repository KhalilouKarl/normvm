import NormVM.DeonticCore

-- StBerG § 74 Abs. 3 (Mitgliedschaft anerkannter Berufsausübungsgesellschaften ohne Sitz im Inland):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS74

open NormVM.DeonticCore

/-- Conditions of StBerG § 74 Abs. 3 as Boolean facts about one firm and one chamber. -/
structure Section74Facts where
  /-- Trigger: die Gesellschaft ist eine anerkannte Berufsausübungsgesellschaft. -/
  recognizedBag : Bool
  /-- Ausnahme: die Gesellschaft hat ihren Sitz im Inland. -/
  hasInlandSeat : Bool
  /-- Die Steuerberaterkammer ist diejenige, die die Gesellschaft anerkannt hat. -/
  recognizedByThisChamber : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the firm is not a recognized Berufsausübungsgesellschaft;
    Holds when the firm has no seat in Germany and this chamber recognized it;
    otherwise Negated. -/
def section74Verdict (f : Section74Facts) : StatutoryVerdict :=
  if f.recognizedBag then
    (if !f.hasInlandSeat && f.recognizedByThisChamber
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No recognized Berufsausübungsgesellschaft: § 74 Abs. 3 is not engaged. -/
def factsSilent : Section74Facts :=
  { recognizedBag := false, hasInlandSeat := false, recognizedByThisChamber := false }

/-- Recognized firm without a seat in Germany, recognized by this chamber. -/
def factsHolds : Section74Facts :=
  { recognizedBag := true, hasInlandSeat := false, recognizedByThisChamber := true }

/-- Same firm as factsHolds, but with a seat in Germany. -/
def factsInland : Section74Facts :=
  { recognizedBag := true, hasInlandSeat := true, recognizedByThisChamber := true }

/-- Recognized firm without a seat in Germany, but recognized by another chamber. -/
def factsOtherChamber : Section74Facts :=
  { recognizedBag := true, hasInlandSeat := false, recognizedByThisChamber := false }

/-- Recognized firm with a seat in Germany and recognized by another chamber. -/
def factsMultiFail : Section74Facts :=
  { recognizedBag := true, hasInlandSeat := true, recognizedByThisChamber := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section74Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section74Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section74Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the seat in Germany from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section74Verdict factsHolds = StatutoryVerdict.holds ∧
    section74Verdict factsInland = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the absence of a seat in Germany, and recognition by this chamber. -/
theorem holds_requires_all_elements (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.holds) :
    f.recognizedBag = true ∧ f.hasInlandSeat = false ∧
    f.recognizedByThisChamber = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the firm is not a recognized Berufsausübungsgesellschaft. -/
theorem silent_requires_no_recognized_bag (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.silent) :
    f.recognizedBag = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS74
