import NormVM.DeonticCore

-- FamFG § 109 Abs. 1 Nr. 2 (Anerkennungshindernis: verfahrenseinleitendes Dokument nicht
-- ordnungsgemäß oder nicht rechtzeitig mitgeteilt). Scientific research artifact.
-- Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS109

open NormVM.DeonticCore

/-- Conditions of FamFG § 109 Abs. 1 Nr. 2 as Boolean facts about one foreign decision. -/
structure Section109Facts where
  /-- Trigger: ein Beteiligter, der sich zur Hauptsache nicht geäußert hat. -/
  meritsNotAddressed : Bool
  /-- Nr. 2: der Beteiligte beruft sich hierauf. -/
  invokesServiceDefect : Bool
  /-- Nr. 2: das verfahrenseinleitende Dokument wurde nicht ordnungsgemäß oder nicht so
      rechtzeitig mitgeteilt, dass er seine Rechte wahrnehmen konnte. -/
  initiatingDocumentDefective : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails (Nr. 2 not engaged);
    Holds only when every condition of Nr. 2 holds; otherwise Negated. -/
def section109Verdict (f : Section109Facts) : StatutoryVerdict :=
  if f.meritsNotAddressed then
    (if f.invokesServiceDefect && f.initiatingDocumentDefective
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: the party addressed the merits, Nr. 2 is not engaged. -/
def factsSilent : Section109Facts :=
  { meritsNotAddressed := false, invokesServiceDefect := false,
    initiatingDocumentDefective := false }

/-- All conditions of Nr. 2 met. -/
def factsHolds : Section109Facts :=
  { meritsNotAddressed := true, invokesServiceDefect := true,
    initiatingDocumentDefective := true }

/-- Same as factsHolds, but the document was properly and timely communicated. -/
def factsNoDefect : Section109Facts :=
  { meritsNotAddressed := true, invokesServiceDefect := true,
    initiatingDocumentDefective := false }

/-- Trigger present, but the party does not invoke Nr. 2 and no defect is shown. -/
def factsMultiFail : Section109Facts :=
  { meritsNotAddressed := true, invokesServiceDefect := false,
    initiatingDocumentDefective := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section109Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section109Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section109Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the document-defect condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section109Verdict factsHolds = StatutoryVerdict.holds ∧
    section109Verdict factsNoDefect = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Nr. 2. -/
theorem holds_requires_all_elements (f : Section109Facts)
    (h : section109Verdict f = StatutoryVerdict.holds) :
    f.meritsNotAddressed = true ∧ f.invokesServiceDefect = true ∧
    f.initiatingDocumentDefective = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger_absent (f : Section109Facts)
    (h : section109Verdict f = StatutoryVerdict.silent) :
    f.meritsNotAddressed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS109
