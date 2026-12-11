import NormVM.DeonticCore

-- VwVfG § 3a Abs. 2 (elektronische Form anstelle der Schriftform): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS3a

open NormVM.DeonticCore

/-- Conditions of VwVfG § 3a Abs. 2 as Boolean facts about one document or declaration. -/
structure S3aFacts where
  /-- Trigger: eine durch Rechtsvorschrift angeordnete Schriftform. -/
  writtenFormRequired : Bool
  /-- Satz 1: soweit durch Rechtsvorschrift etwas anderes bestimmt ist. -/
  otherRuleDetermined : Bool
  /-- Satz 2: elektronisches Dokument mit qualifizierter elektronischer Signatur. -/
  qesSigned : Bool
  /-- Satz 3: Signierung mit einem Pseudonym, das die Identifizierung nicht unmittelbar ermöglicht. -/
  pseudonymSignature : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no written form is ordered by law;
    Holds only when no other rule applies, the qualified electronic signature is present
    and no non-identifying pseudonym is used; otherwise Negated. -/
def s3aVerdict (f : S3aFacts) : StatutoryVerdict :=
  if f.writtenFormRequired then
    (if !f.otherRuleDetermined && f.qesSigned && !f.pseudonymSignature
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No statutory written form: § 3a Abs. 2 is not engaged. -/
def factsSilent : S3aFacts :=
  { writtenFormRequired := false, otherRuleDetermined := false, qesSigned := false,
    pseudonymSignature := false }

/-- Written form required, no other rule, qualified electronic signature, no pseudonym. -/
def factsHolds : S3aFacts :=
  { writtenFormRequired := true, otherRuleDetermined := false, qesSigned := true,
    pseudonymSignature := false }

/-- Same as factsHolds, but without the qualified electronic signature. -/
def factsNoQes : S3aFacts :=
  { writtenFormRequired := true, otherRuleDetermined := false, qesSigned := false,
    pseudonymSignature := false }

/-- Several conditions failing: other rule applies, no qualified signature, pseudonym used. -/
def factsMultiFail : S3aFacts :=
  { writtenFormRequired := true, otherRuleDetermined := true, qesSigned := false,
    pseudonymSignature := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : s3aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s3aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s3aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the qualified electronic signature from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    s3aVerdict factsHolds = StatutoryVerdict.holds ∧
    s3aVerdict factsNoQes = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the absence of another rule, the qualified signature
    and the absence of the non-identifying pseudonym. -/
theorem holds_requires_all_elements (f : S3aFacts)
    (h : s3aVerdict f = StatutoryVerdict.holds) :
    f.writtenFormRequired = true ∧ f.otherRuleDetermined = false ∧
    f.qesSigned = true ∧ f.pseudonymSignature = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no written form is ordered by law. -/
theorem silent_requires_no_written_form (f : S3aFacts)
    (h : s3aVerdict f = StatutoryVerdict.silent) :
    f.writtenFormRequired = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS3a
