import NormVM.DeonticCore

-- EStG § 6c Abs. 2 Satz 1 (Verzeichnispflicht bei der Übertragung stiller Reserven).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS6c

open NormVM.DeonticCore

/-- Conditions of EStG § 6c Abs. 2 Satz 1 as Boolean facts about one asset. -/
structure Section6cFacts where
  /-- Trigger: für das Wirtschaftsgut ist ein Abzug vorgenommen worden. -/
  abzugVorgenommen : Bool
  /-- Abs. 1 Satz 1: Gewinn nach § 4 Abs. 3 oder Einkünfte aus Land- und Forstwirtschaft nach Durchschnittssätzen. -/
  gewinnermittlungAbs3OderDurchschnitt : Bool
  /-- Abs. 2 Satz 1: Aufnahme in besondere, laufend zu führende Verzeichnisse. -/
  verzeichnisAufgenommen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no deduction was made for the asset;
    Holds only when the profit-method premise and the register requirement both hold;
    otherwise Negated. -/
def section6cVerdict (f : Section6cFacts) : StatutoryVerdict :=
  if f.abzugVorgenommen then
    (if f.gewinnermittlungAbs3OderDurchschnitt && f.verzeichnisAufgenommen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No deduction for the asset: § 6c Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section6cFacts :=
  { abzugVorgenommen := false, gewinnermittlungAbs3OderDurchschnitt := false,
    verzeichnisAufgenommen := false }

/-- Deduction made, profit method met, asset recorded in the registers (all conditions met). -/
def factsHolds : Section6cFacts :=
  { abzugVorgenommen := true, gewinnermittlungAbs3OderDurchschnitt := true,
    verzeichnisAufgenommen := true }

/-- Same as factsHolds, but the asset is not included in the registers. -/
def factsNoRecord : Section6cFacts :=
  { abzugVorgenommen := true, gewinnermittlungAbs3OderDurchschnitt := true,
    verzeichnisAufgenommen := false }

/-- Deduction made and recorded, but the profit method of § 4 Abs. 3 or flat-rate averages is not used. -/
def factsNoMethod : Section6cFacts :=
  { abzugVorgenommen := true, gewinnermittlungAbs3OderDurchschnitt := false,
    verzeichnisAufgenommen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section6cVerdict factsNoRecord = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section6cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the register requirement from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section6cVerdict factsHolds = StatutoryVerdict.holds ∧
    section6cVerdict factsNoRecord = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the profit-method premise and the register requirement. -/
theorem holds_requires_all_elements (f : Section6cFacts)
    (h : section6cVerdict f = StatutoryVerdict.holds) :
    f.abzugVorgenommen = true ∧ f.gewinnermittlungAbs3OderDurchschnitt = true ∧
    f.verzeichnisAufgenommen = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no deduction was made for the asset. -/
theorem silent_requires_no_deduction (f : Section6cFacts)
    (h : section6cVerdict f = StatutoryVerdict.silent) :
    f.abzugVorgenommen = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS6c
