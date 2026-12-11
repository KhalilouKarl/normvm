import NormVM.DeonticCore

-- IfSG § 45 Abs. 1 (Erlaubnisfreiheit für bestimmte mikrobiologische Untersuchungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS45

open NormVM.DeonticCore

/-- Conditions of IfSG § 45 Abs. 1 as Boolean facts about one examination. -/
structure Section45Facts where
  /-- Trigger: mikrobiologische Untersuchung mittels eingeschränkter kultureller Verfahren. -/
  microbiologicalCultureExamination : Bool
  /-- Person ist zur selbständigen Ausübung des Berufs als Arzt, Zahnarzt oder Tierarzt berechtigt. -/
  professionPhysicianDentistVet : Bool
  /-- Untersuchungen dienen der unmittelbaren Behandlung der eigenen Patienten in der eigenen Praxis. -/
  ownPatientsOwnPractice : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no restricted culture examination is carried out;
    Holds only when the examination is carried out and both person and scope conditions hold;
    otherwise Negated. -/
def section45Verdict (f : Section45Facts) : StatutoryVerdict :=
  if f.microbiologicalCultureExamination then
    (if f.professionPhysicianDentistVet && f.ownPatientsOwnPractice
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No restricted culture examination: § 45 Abs. 1 is not engaged. -/
def factsSilent : Section45Facts :=
  { microbiologicalCultureExamination := false, professionPhysicianDentistVet := false,
    ownPatientsOwnPractice := false }

/-- Examination by a physician, dentist or veterinarian for own patients in own practice. -/
def factsHolds : Section45Facts :=
  { microbiologicalCultureExamination := true, professionPhysicianDentistVet := true,
    ownPatientsOwnPractice := true }

/-- Same as factsHolds, but the person lacks the entitlement. -/
def factsNoProfession : Section45Facts :=
  { microbiologicalCultureExamination := true, professionPhysicianDentistVet := false,
    ownPatientsOwnPractice := true }

/-- Trigger and entitlement present, examination not limited to own patients. -/
def factsNoOwnPatients : Section45Facts :=
  { microbiologicalCultureExamination := true, professionPhysicianDentistVet := true,
    ownPatientsOwnPractice := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section45Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness (both conditions fail). -/
theorem negated_witness :
    section45Verdict { microbiologicalCultureExamination := true,
                       professionPhysicianDentistVet := false,
                       ownPatientsOwnPractice := false } = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section45Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the own-patients condition turns Holds into Negated. -/
theorem boundary_witness :
    section45Verdict factsHolds = StatutoryVerdict.holds ∧
    section45Verdict factsNoOwnPatients = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both person and scope conditions. -/
theorem holds_requires_all_elements (f : Section45Facts)
    (h : section45Verdict f = StatutoryVerdict.holds) :
    f.microbiologicalCultureExamination = true ∧ f.professionPhysicianDentistVet = true ∧
    f.ownPatientsOwnPractice = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_examination (f : Section45Facts)
    (h : section45Verdict f = StatutoryVerdict.silent) :
    f.microbiologicalCultureExamination = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS45
