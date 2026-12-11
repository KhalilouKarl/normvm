import NormVM.DeonticCore

-- ZPO § 799a Abs. 1 Satz 1 (Schadensersatzpflicht bei Vollstreckung aus Urkunden durch anderen Gläubiger): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS799a

open NormVM.DeonticCore

/-- Conditions of ZPO § 799a Abs. 1 Satz 1 as Boolean facts about one enforcement. -/
structure Section799aFacts where
  /-- Trigger: ein anderer als der in der Urkunde bezeichnete Gläubiger betreibt die Vollstreckung. -/
  otherCreditorEnforces : Bool
  /-- Der Eigentümer hat sich in einer Urkunde nach § 794 Abs. 1 Nr. 5 der sofortigen Zwangsvollstreckung
      in das Grundstück unterworfen (Hypothek oder Grundschuld). -/
  ownerSubmissionInDeed : Bool
  /-- Die Vollstreckung aus der Urkunde wird für unzulässig erklärt. -/
  enforcementDeclaredInadmissible : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when another creditor does not enforce; Holds only when the owner's
    submission in the deed and the declaration of inadmissibility both hold; otherwise Negated. -/
def section799aVerdict (f : Section799aFacts) : StatutoryVerdict :=
  if f.otherCreditorEnforces then
    (if f.ownerSubmissionInDeed && f.enforcementDeclaredInadmissible
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No enforcement by another creditor: § 799a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section799aFacts :=
  { otherCreditorEnforces := false, ownerSubmissionInDeed := false,
    enforcementDeclaredInadmissible := false }

/-- Enforcement by another creditor, owner's submission in the deed, and inadmissibility declared
    (all conditions met). -/
def factsHolds : Section799aFacts :=
  { otherCreditorEnforces := true, ownerSubmissionInDeed := true,
    enforcementDeclaredInadmissible := true }

/-- Same as factsHolds, but the enforcement is not declared inadmissible. -/
def factsNotDeclared : Section799aFacts :=
  { otherCreditorEnforces := true, ownerSubmissionInDeed := true,
    enforcementDeclaredInadmissible := false }

/-- Enforcement by another creditor, but neither the owner's submission nor the declaration holds. -/
def factsMultiFail : Section799aFacts :=
  { otherCreditorEnforces := true, ownerSubmissionInDeed := false,
    enforcementDeclaredInadmissible := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section799aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section799aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section799aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the declaration of inadmissibility from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section799aVerdict factsHolds = StatutoryVerdict.holds ∧
    section799aVerdict factsNotDeclared = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section799aFacts)
    (h : section799aVerdict f = StatutoryVerdict.holds) :
    f.otherCreditorEnforces = true ∧ f.ownerSubmissionInDeed = true ∧
    f.enforcementDeclaredInadmissible = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no other creditor enforces. -/
theorem silent_requires_no_enforcement (f : Section799aFacts)
    (h : section799aVerdict f = StatutoryVerdict.silent) :
    f.otherCreditorEnforces = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS799a
