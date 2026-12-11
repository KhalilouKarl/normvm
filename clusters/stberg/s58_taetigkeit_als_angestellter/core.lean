import NormVM.DeonticCore

-- StBerG § 58 Abs. 1 Satz 2 Nr. 4 (Angestellte von Genossenschaften oder anderen Personenvereinigungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS58

open NormVM.DeonticCore

/-- Conditions of StBerG § 58 Satz 2 Nr. 4 as Boolean facts about one employment. -/
structure Section58Facts where
  /-- Trigger: Arbeitgeber ist eine Genossenschaft oder andere Personenvereinigung. -/
  employerCooperativeOrAssociation : Bool
  /-- Buchst. a: deren Mitglieder ausschließlich Personen und Gesellschaften im Sinne des § 3 sind. -/
  membersOnlyEligible : Bool
  /-- Buchst. b: deren Zweck ausschließlich der Betrieb von Einrichtungen zur Unterstützung der Mitglieder ist. -/
  purposeSupportFacilitiesOnly : Bool
  deriving DecidableEq, Repr

/-- Silent when the employer is not a cooperative or association of persons;
    Holds only when both lit. a and lit. b are met; otherwise Negated. -/
def section58Verdict (f : Section58Facts) : StatutoryVerdict :=
  if f.employerCooperativeOrAssociation then
    (if f.membersOnlyEligible && f.purposeSupportFacilitiesOnly
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Employer is not a cooperative or association: § 58 Satz 2 Nr. 4 is not engaged. -/
def factsSilent : Section58Facts :=
  { employerCooperativeOrAssociation := false, membersOnlyEligible := false,
    purposeSupportFacilitiesOnly := false }

/-- Cooperative or association meeting both lit. a and lit. b. -/
def factsHolds : Section58Facts :=
  { employerCooperativeOrAssociation := true, membersOnlyEligible := true,
    purposeSupportFacilitiesOnly := true }

/-- Same as factsHolds, but the purpose condition of lit. b fails. -/
def factsPurposeFails : Section58Facts :=
  { employerCooperativeOrAssociation := true, membersOnlyEligible := true,
    purposeSupportFacilitiesOnly := false }

/-- Cooperative or association where both lit. a and lit. b fail. -/
def factsMultiFail : Section58Facts :=
  { employerCooperativeOrAssociation := true, membersOnlyEligible := false,
    purposeSupportFacilitiesOnly := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section58Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section58Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section58Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only lit. b from met to unmet turns Holds into Negated. -/
theorem boundary_witness :
    section58Verdict factsHolds = StatutoryVerdict.holds ∧
    section58Verdict factsPurposeFails = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both lit. a and lit. b. -/
theorem holds_requires_all_elements (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.holds) :
    f.employerCooperativeOrAssociation = true ∧ f.membersOnlyEligible = true ∧
    f.purposeSupportFacilitiesOnly = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the employer is not a cooperative or association. -/
theorem silent_requires_no_employer (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.silent) :
    f.employerCooperativeOrAssociation = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS58
