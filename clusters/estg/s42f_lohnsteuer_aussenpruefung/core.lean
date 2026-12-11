import NormVM.DeonticCore

-- EStG § 42f Abs. 2 Satz 2 und 3 (Auskunftspflicht der Arbeitnehmer bei der Lohnsteuer-Außenprüfung):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS42f

open NormVM.DeonticCore

/-- Conditions of EStG § 42f Abs. 2 Satz 2 und 3 as Boolean facts about one audit. -/
structure Section42fFacts where
  /-- Trigger: die Außenprüfung der Lohnsteuer wird durch den mit der Prüfung Beauftragten durchgeführt. -/
  auditByAuthorisedPerson : Bool
  /-- Satz 2 und 3: die Person ist Arbeitnehmer des Arbeitgebers, oder es ist streitig, ob sie es ist oder war. -/
  personIsOrDisputedEmployee : Bool
  /-- Satz 2: gewünscht ist eine Auskunft über Art und Höhe der Einnahmen. -/
  requestedInfoConcernsIncome : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no audit is carried out by the authorised person;
    Holds only when the person and the requested information both meet the conditions;
    otherwise Negated. -/
def section42fVerdict (f : Section42fFacts) : StatutoryVerdict :=
  if f.auditByAuthorisedPerson then
    (if f.personIsOrDisputedEmployee && f.requestedInfoConcernsIncome
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No audit by the authorised person: § 42f Abs. 2 Satz 2 is not engaged. -/
def factsSilent : Section42fFacts :=
  { auditByAuthorisedPerson := false, personIsOrDisputedEmployee := false,
    requestedInfoConcernsIncome := false }

/-- Audit under way, the person is an employee, and income information is requested. -/
def factsHolds : Section42fFacts :=
  { auditByAuthorisedPerson := true, personIsOrDisputedEmployee := true,
    requestedInfoConcernsIncome := true }

/-- Audit under way, the person is not an employee and the status is not disputed,
    and income information is requested. -/
def factsNoEmployee : Section42fFacts :=
  { auditByAuthorisedPerson := true, personIsOrDisputedEmployee := false,
    requestedInfoConcernsIncome := true }

/-- Audit under way, the person is an employee, but the request concerns other matters. -/
def factsNoIncomeInfo : Section42fFacts :=
  { auditByAuthorisedPerson := true, personIsOrDisputedEmployee := true,
    requestedInfoConcernsIncome := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section42fVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section42fVerdict factsNoEmployee = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section42fVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the employee condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section42fVerdict factsHolds = StatutoryVerdict.holds ∧
    section42fVerdict factsNoEmployee = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 2 and 3 and the trigger. -/
theorem holds_requires_all_elements (f : Section42fFacts)
    (h : section42fVerdict f = StatutoryVerdict.holds) :
    f.auditByAuthorisedPerson = true ∧ f.personIsOrDisputedEmployee = true ∧
    f.requestedInfoConcernsIncome = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no audit is carried out by the authorised person. -/
theorem silent_requires_no_audit (f : Section42fFacts)
    (h : section42fVerdict f = StatutoryVerdict.silent) :
    f.auditByAuthorisedPerson = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS42f
