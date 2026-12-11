import NormVM.DeonticCore

-- EStG § 4b Abs. 1 (Direktversicherung nicht dem Betriebsvermögen zuzurechnen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS4b

open NormVM.DeonticCore

/-- Conditions of EStG § 4b Abs. 1 Satz 1 and Satz 2 as Boolean facts about one direct insurance contract. -/
structure Section4bFacts where
  /-- Trigger: Direktversicherung aus betrieblichem Anlass durch einen Steuerpflichtigen abgeschlossen. -/
  directInsuranceBusinessOccasion : Bool
  /-- Satz 1: am Schluss des Wirtschaftsjahres sind die versicherte Person oder ihre Hinterbliebenen bezugsberechtigt. -/
  beneficiaryAtYearEnd : Bool
  /-- Satz 2: Ansprüche aus dem Versicherungsvertrag abgetreten oder beliehen. -/
  assignedOrPledged : Bool
  /-- Satz 2: schriftliche Verpflichtung gegenüber der bezugsberechtigten Person. -/
  writtenCommitmentToBeneficiary : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when the beneficiary condition holds
    and either no assignment or pledge exists or the written commitment is given; otherwise Negated. -/
def section4bVerdict (f : Section4bFacts) : StatutoryVerdict :=
  if f.directInsuranceBusinessOccasion then
    (if f.beneficiaryAtYearEnd && (!f.assignedOrPledged || f.writtenCommitmentToBeneficiary)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No direct insurance for business reasons: § 4b Abs. 1 is not engaged. -/
def factsSilent : Section4bFacts :=
  { directInsuranceBusinessOccasion := false, beneficiaryAtYearEnd := false,
    assignedOrPledged := false, writtenCommitmentToBeneficiary := false }

/-- Business-occasion insurance with the insured person entitled as beneficiary, no assignment. -/
def factsHolds : Section4bFacts :=
  { directInsuranceBusinessOccasion := true, beneficiaryAtYearEnd := true,
    assignedOrPledged := false, writtenCommitmentToBeneficiary := false }

/-- Same as factsHolds without the beneficiary condition. -/
def factsNoBeneficiary : Section4bFacts :=
  { directInsuranceBusinessOccasion := true, beneficiaryAtYearEnd := false,
    assignedOrPledged := false, writtenCommitmentToBeneficiary := false }

/-- Assignment or pledge with the written commitment given: Holds through Satz 2. -/
def factsAssignedWithCommitment : Section4bFacts :=
  { directInsuranceBusinessOccasion := true, beneficiaryAtYearEnd := true,
    assignedOrPledged := true, writtenCommitmentToBeneficiary := true }

/-- Assignment or pledge without the written commitment: Negated. -/
def factsAssignedNoCommitment : Section4bFacts :=
  { directInsuranceBusinessOccasion := true, beneficiaryAtYearEnd := true,
    assignedOrPledged := true, writtenCommitmentToBeneficiary := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4bVerdict factsAssignedNoCommitment = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the beneficiary condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section4bVerdict factsHolds = StatutoryVerdict.holds ∧
    section4bVerdict factsNoBeneficiary = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the beneficiary condition, and either no assignment or pledge
    or the written commitment of Satz 2. -/
theorem holds_requires_all_elements (f : Section4bFacts)
    (h : section4bVerdict f = StatutoryVerdict.holds) :
    f.directInsuranceBusinessOccasion = true ∧ f.beneficiaryAtYearEnd = true ∧
    (f.assignedOrPledged = false ∨ f.writtenCommitmentToBeneficiary = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section4bFacts)
    (h : section4bVerdict f = StatutoryVerdict.silent) :
    f.directInsuranceBusinessOccasion = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS4b
