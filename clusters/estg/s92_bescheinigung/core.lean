import NormVM.DeonticCore

-- EStG § 92 Abs. 2 (Entfall der jährlichen Bescheinigung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS92

open NormVM.DeonticCore

/-- Conditions of EStG § 92 Abs. 2 Satz 2 as Boolean facts. -/
structure Section92Facts where
  /-- Trigger: es wurde zuvor eine Bescheinigung erteilt (Vergleichsgrundlage "zuletzt erteilten Bescheinigung"). -/
  previousCertificateIssued : Bool
  /-- Satz 2: zu Satz 1 Nummer 1, 2, 6 und 7 sind keine Angaben erforderlich. -/
  noInfoRequiredNr1267 : Bool
  /-- Satz 2: zu Satz 1 Nummer 3 bis 5 ergeben sich keine Änderungen gegenüber der zuletzt erteilten Bescheinigung. -/
  noChangeNr345 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no previous certificate exists to compare with;
    Holds only when both conditions of Satz 2 hold; otherwise Negated. -/
def section92Verdict (f : Section92Facts) : StatutoryVerdict :=
  if f.previousCertificateIssued then
    (if f.noInfoRequiredNr1267 && f.noChangeNr345
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No previous certificate: Satz 2 has no comparison basis. -/
def factsSilent : Section92Facts :=
  { previousCertificateIssued := false, noInfoRequiredNr1267 := false, noChangeNr345 := false }

/-- Previous certificate exists, no information needed for Nummer 1, 2, 6, 7 and no change
    in Nummer 3 to 5: the annual certificate is not required. -/
def factsHolds : Section92Facts :=
  { previousCertificateIssued := true, noInfoRequiredNr1267 := true, noChangeNr345 := true }

/-- Previous certificate exists, but both conditions fail. -/
def factsMultiFail : Section92Facts :=
  { previousCertificateIssued := true, noInfoRequiredNr1267 := false, noChangeNr345 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section92Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section92Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section92Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the change condition (Nummer 3 to 5) from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section92Verdict factsHolds = StatutoryVerdict.holds ∧
    section92Verdict { factsHolds with noChangeNr345 := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces both conditions of Satz 2 and the previous certificate. -/
theorem holds_requires_all_elements (f : Section92Facts)
    (h : section92Verdict f = StatutoryVerdict.holds) :
    f.previousCertificateIssued = true ∧ f.noInfoRequiredNr1267 = true ∧
    f.noChangeNr345 = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no previous certificate exists. -/
theorem silent_requires_no_previous (f : Section92Facts)
    (h : section92Verdict f = StatutoryVerdict.silent) :
    f.previousCertificateIssued = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS92
