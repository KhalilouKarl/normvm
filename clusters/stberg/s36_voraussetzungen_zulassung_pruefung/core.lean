import NormVM.DeonticCore

-- StBerG § 36 Abs. 1 Satz 1 (Zulassung zur Steuerberaterprüfung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS36

open NormVM.DeonticCore

/-- Conditions of StBerG § 36 Abs. 1 Satz 1 as Boolean facts about one applicant. -/
structure Section36Facts where
  /-- Trigger: der Bewerber begehrt die Zulassung zur Steuerberaterprüfung. -/
  admissionRequested : Bool
  /-- Satz 1 Nr. 1: Hochschulstudium erfolgreich abgeschlossen. -/
  degreeCompleted : Bool
  /-- Satz 1 Nr. 2 und Satz 2: danach praktisch tätig für den erforderlichen Zeitraum. -/
  practicePeriodMet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no admission is requested; Holds only when
    the degree and the practice period are both established; otherwise Negated. -/
def section36Verdict (f : Section36Facts) : StatutoryVerdict :=
  if f.admissionRequested then
    (if f.degreeCompleted && f.practicePeriodMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No admission requested: § 36 Abs. 1 is not engaged. -/
def factsSilent : Section36Facts :=
  { admissionRequested := false, degreeCompleted := false, practicePeriodMet := false }

/-- Applicant with a qualifying degree and the required practice period. -/
def factsHolds : Section36Facts :=
  { admissionRequested := true, degreeCompleted := true, practicePeriodMet := true }

/-- Same applicant as factsHolds, but the practice period is not established. -/
def factsNoPractice : Section36Facts :=
  { admissionRequested := true, degreeCompleted := true, practicePeriodMet := false }

/-- Applicant without a qualifying degree and without the practice period. -/
def factsMultiFail : Section36Facts :=
  { admissionRequested := true, degreeCompleted := false, practicePeriodMet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section36Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section36Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section36Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the practice period from established to not established
    turns Holds into Negated. -/
theorem boundary_witness :
    section36Verdict factsHolds = StatutoryVerdict.holds ∧
    section36Verdict factsNoPractice = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section36Facts)
    (h : section36Verdict f = StatutoryVerdict.holds) :
    f.admissionRequested = true ∧ f.degreeCompleted = true ∧ f.practicePeriodMet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS36
