import NormVM.DeonticCore

-- EStG § 48a Abs. 3 (Haftung des Leistungsempfängers für den Abzugsbetrag): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS48a

open NormVM.DeonticCore

/-- Conditions of EStG § 48a Abs. 3 as Boolean facts about one withholding case. -/
structure Section48aFacts where
  /-- Trigger: der Abzugsbetrag ist nicht oder zu niedrig abgeführt worden (Satz 1). -/
  withholdingUnderpaid : Bool
  /-- Satz 2: im Zeitpunkt der Gegenleistung lag eine Freistellungsbescheinigung (§ 48b) vor. -/
  freistellungAtPayment : Bool
  /-- Satz 3: die Bescheinigung wurde durch unlautere Mittel oder falsche Angaben erwirkt,
      und dies war bekannt oder infolge grober Fahrlässigkeit nicht bekannt. -/
  certificateFraudKnown : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the withholding amount is not underpaid;
    Holds when the amount is underpaid and no certificate protects the recipient
    (or the certificate cannot be relied on under Satz 3); otherwise Negated. -/
def section48aVerdict (f : Section48aFacts) : StatutoryVerdict :=
  if f.withholdingUnderpaid then
    (if (!f.freistellungAtPayment) || f.certificateFraudKnown
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No underpayment: § 48a Abs. 3 is not engaged. -/
def factsSilent : Section48aFacts :=
  { withholdingUnderpaid := false, freistellungAtPayment := false, certificateFraudKnown := false }

/-- Underpaid amount, no exemption certificate at the time of the consideration. -/
def factsHolds : Section48aFacts :=
  { withholdingUnderpaid := true, freistellungAtPayment := false, certificateFraudKnown := false }

/-- Underpaid amount, certificate present, no fraud: the Satz 2 exemption applies. -/
def factsExempt : Section48aFacts :=
  { withholdingUnderpaid := true, freistellungAtPayment := true, certificateFraudKnown := false }

/-- Same as factsExempt, but the certificate was obtained by fraud known to the recipient. -/
def factsFraudKnown : Section48aFacts :=
  { withholdingUnderpaid := true, freistellungAtPayment := true, certificateFraudKnown := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48aVerdict factsExempt = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundaries: (a) flipping only the certificate from absent to present turns Holds into
    Negated; (b) flipping only the fraud element from absent to present turns Negated into Holds. -/
theorem boundary_witness :
    section48aVerdict factsHolds = StatutoryVerdict.holds ∧
    section48aVerdict factsExempt = StatutoryVerdict.negated ∧
    section48aVerdict factsFraudKnown = StatutoryVerdict.holds := by
  decide

/-- Holds forces the underpayment and either the absence of the certificate or known fraud. -/
theorem holds_requires_underpayment_and_no_protection (f : Section48aFacts)
    (h : section48aVerdict f = StatutoryVerdict.holds) :
    f.withholdingUnderpaid = true ∧
    (f.freistellungAtPayment = false ∨ f.certificateFraudKnown = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the withholding amount is not underpaid. -/
theorem silent_requires_no_underpayment (f : Section48aFacts)
    (h : section48aVerdict f = StatutoryVerdict.silent) :
    f.withholdingUnderpaid = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS48a
