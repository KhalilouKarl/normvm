import NormVM.DeonticCore

-- StBerG § 17 Abs. 2 (Bestellung eines Beauftragten zur Abwicklung schwebender Steuersachen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS17

open NormVM.DeonticCore

/-- Conditions of StBerG § 17 Abs. 2 as Boolean facts about one appointment. -/
structure Section17Facts where
  /-- Trigger: für die Bestellung eines Beauftragten nach Abs. 1 ist zu prüfen, ob die Voraussetzungen des Abs. 2 vorliegen. -/
  appointmentInQuestion : Bool
  /-- Abs. 2 Nr. 1: der Beauftragte erfüllt eine der in § 20 Absatz 2 bezeichneten Voraussetzungen. -/
  meets20Abs2Requirement : Bool
  /-- Abs. 2 Nr. 2: der Beauftragte verfügt über einen Versicherungsschutz für die Abwicklung. -/
  hasInsuranceCover : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appointment is under review;
    Holds only when both conditions of Abs. 2 are met;
    otherwise Negated. -/
def section17Verdict (f : Section17Facts) : StatutoryVerdict :=
  if f.appointmentInQuestion then
    (if f.meets20Abs2Requirement && f.hasInsuranceCover
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appointment under review: Abs. 2 is not engaged. -/
def factsSilent : Section17Facts :=
  { appointmentInQuestion := false, meets20Abs2Requirement := false, hasInsuranceCover := false }

/-- Appointment under review, both conditions of Abs. 2 met. -/
def factsHolds : Section17Facts :=
  { appointmentInQuestion := true, meets20Abs2Requirement := true, hasInsuranceCover := true }

/-- Appointment under review, no insurance cover (Abs. 2 Nr. 2 fails). -/
def factsNoInsurance : Section17Facts :=
  { appointmentInQuestion := true, meets20Abs2Requirement := true, hasInsuranceCover := false }

/-- Appointment under review, both conditions fail. -/
def factsMultiFail : Section17Facts :=
  { appointmentInQuestion := true, meets20Abs2Requirement := false, hasInsuranceCover := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section17Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section17Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 Nr. 2 insurance condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section17Verdict factsHolds = StatutoryVerdict.holds ∧
    section17Verdict factsNoInsurance = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Abs. 2. -/
theorem holds_requires_all_elements (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.appointmentInQuestion = true ∧ f.meets20Abs2Requirement = true ∧
    f.hasInsuranceCover = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no appointment is under review. -/
theorem silent_requires_no_appointment (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.silent) :
    f.appointmentInQuestion = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS17
