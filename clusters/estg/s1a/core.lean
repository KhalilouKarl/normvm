import NormVM.DeonticCore

-- EStG § 1a Abs. 1 Nr. 1 (Sonderausgabenabzug bei Empfängern ohne unbeschränkte Steuerpflicht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS1a

open NormVM.DeonticCore

/-- Conditions of EStG § 1a Abs. 1 Nr. 1 as Boolean facts about one payment. -/
structure S1aFacts where
  /-- Trigger: Staatsangehöriger eines EU- oder EWR-Staates, nach § 1 Abs. 1 oder Abs. 3 unbeschränkt steuerpflichtig. -/
  euEwrNationalTaxpayerUnbeschraenkt : Bool
  /-- Satz 1: der Empfänger ist nicht unbeschränkt einkommensteuerpflichtig. -/
  recipientNotUnbeschraenkt : Bool
  /-- Satz 2 Buchst. a: Wohnsitz oder gewöhnlicher Aufenthalt des Empfängers in einem anderen EU- oder EWR-Staat. -/
  recipientResidenceEuEwr : Bool
  /-- Satz 2 Buchst. b: Besteuerung beim Empfänger durch Bescheinigung der ausländischen Steuerbehörde nachgewiesen. -/
  taxProofCertificate : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when every condition of
    Nr. 1 holds; otherwise Negated. -/
def s1aVerdict (f : S1aFacts) : StatutoryVerdict :=
  if f.euEwrNationalTaxpayerUnbeschraenkt then
    (if f.recipientNotUnbeschraenkt && f.recipientResidenceEuEwr && f.taxProofCertificate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 1a Abs. 1 is not engaged. -/
def factsSilent : S1aFacts :=
  { euEwrNationalTaxpayerUnbeschraenkt := false, recipientNotUnbeschraenkt := false,
    recipientResidenceEuEwr := false, taxProofCertificate := false }

/-- Trigger present and every condition of Nr. 1 met. -/
def factsHolds : S1aFacts :=
  { euEwrNationalTaxpayerUnbeschraenkt := true, recipientNotUnbeschraenkt := true,
    recipientResidenceEuEwr := true, taxProofCertificate := true }

/-- Same as factsHolds, but the foreign tax certificate is not provided. -/
def factsNoCertificate : S1aFacts :=
  { euEwrNationalTaxpayerUnbeschraenkt := true, recipientNotUnbeschraenkt := true,
    recipientResidenceEuEwr := true, taxProofCertificate := false }

/-- Trigger present with several conditions failing. -/
def factsMultiFail : S1aFacts :=
  { euEwrNationalTaxpayerUnbeschraenkt := true, recipientNotUnbeschraenkt := false,
    recipientResidenceEuEwr := false, taxProofCertificate := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : s1aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s1aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s1aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Buchst. b certificate from present to absent turns Holds
    into Negated. -/
theorem boundary_witness :
    s1aVerdict factsHolds = StatutoryVerdict.holds ∧
    s1aVerdict factsNoCertificate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Nr. 1. -/
theorem holds_requires_all_elements (f : S1aFacts)
    (h : s1aVerdict f = StatutoryVerdict.holds) :
    f.euEwrNationalTaxpayerUnbeschraenkt = true ∧ f.recipientNotUnbeschraenkt = true ∧
    f.recipientResidenceEuEwr = true ∧ f.taxProofCertificate = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : S1aFacts)
    (h : s1aVerdict f = StatutoryVerdict.silent) :
    f.euEwrNationalTaxpayerUnbeschraenkt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS1a
