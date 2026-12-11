import NormVM.DeonticCore

-- StBerG § 35 Abs. 1 Satz 1 (Voraussetzung der Bestellung als Steuerberater): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS35

open NormVM.DeonticCore

/-- Conditions of StBerG § 35 Abs. 1 Satz 1 as Boolean facts about one application. -/
structure Stberg35Facts where
  /-- Trigger: die Bestellung als Steuerberater wird begehrt. -/
  appointmentSought : Bool
  /-- Die Prüfung als Steuerberater ist bestanden. -/
  examPassed : Bool
  /-- Von dieser Prüfung ist befreit worden. -/
  exemptedFromExam : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appointment is sought; Holds when the examination
    was passed or an exemption was granted; otherwise Negated. -/
def stberg35Verdict (f : Stberg35Facts) : StatutoryVerdict :=
  if f.appointmentSought then
    (if f.examPassed || f.exemptedFromExam then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appointment sought: § 35 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Stberg35Facts :=
  { appointmentSought := false, examPassed := false, exemptedFromExam := false }

/-- Appointment sought, examination passed, no exemption. -/
def factsHoldsExam : Stberg35Facts :=
  { appointmentSought := true, examPassed := true, exemptedFromExam := false }

/-- Appointment sought, no examination passed, exemption granted. -/
def factsHoldsExempt : Stberg35Facts :=
  { appointmentSought := true, examPassed := false, exemptedFromExam := true }

/-- Appointment sought, neither examination passed nor exemption granted. -/
def factsNegated : Stberg35Facts :=
  { appointmentSought := true, examPassed := false, exemptedFromExam := false }

/-- Appointment not sought, but the qualification facts are present. -/
def factsSilentQualified : Stberg35Facts :=
  { appointmentSought := false, examPassed := true, exemptedFromExam := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : stberg35Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : stberg35Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : stberg35Verdict factsHoldsExam = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the examination fact from passed to not passed turns Holds into
    Negated (exemption absent in both inputs). -/
theorem boundary_witness :
    stberg35Verdict factsHoldsExam = StatutoryVerdict.holds ∧
    stberg35Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Boundary: flipping only the exemption fact from granted to not granted turns Holds into
    Negated (examination absent in both inputs). -/
theorem boundary_exempted_witness :
    stberg35Verdict factsHoldsExempt = StatutoryVerdict.holds ∧
    stberg35Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two qualification facts. -/
theorem holds_requires_qualification (f : Stberg35Facts)
    (h : stberg35Verdict f = StatutoryVerdict.holds) :
    f.appointmentSought = true ∧ (f.examPassed || f.exemptedFromExam) = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no appointment is sought. -/
theorem silent_requires_no_appointment (f : Stberg35Facts)
    (h : stberg35Verdict f = StatutoryVerdict.silent) :
    f.appointmentSought = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS35
