import NormVM.DeonticCore

-- EStG § 13b Abs. 1 Satz 1 (Einkünfte aus landwirtschaftlicher Tierzucht und Tierhaltung von
-- Genossenschaften, Gesellschaften und Vereinen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS13b

open NormVM.DeonticCore

/-- Conditions of EStG § 13b Abs. 1 Satz 1 as Boolean facts about one entity. -/
structure Section13bFacts where
  /-- Trigger: Einkünfte aus landwirtschaftlicher Tierzucht und Tierhaltung. -/
  tierhaltungEinkuenfte : Bool
  /-- Nr. 1: alle Gesellschafter oder Mitglieder erfüllen Buchst. a bis d. -/
  alleMitgliederNr1 : Bool
  /-- Nr. 2: keine der Grenzen (Buchst. a und b) wird nachhaltig überschritten. -/
  vieheinheitenGrenzenNichtUeberschritten : Bool
  /-- Nr. 3: die Betriebe liegen nicht mehr als 40 Kilometer entfernt. -/
  betriebeHoechstens40Km : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds only when every
    Satz 1 condition holds; otherwise Negated. -/
def section13bVerdict (f : Section13bFacts) : StatutoryVerdict :=
  if f.tierhaltungEinkuenfte then
    (if f.alleMitgliederNr1 && f.vieheinheitenGrenzenNichtUeberschritten && f.betriebeHoechstens40Km
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Tierzucht or Tierhaltung income: § 13b Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section13bFacts :=
  { tierhaltungEinkuenfte := false, alleMitgliederNr1 := false,
    vieheinheitenGrenzenNichtUeberschritten := false, betriebeHoechstens40Km := false }

/-- Trigger present and all three conditions met. -/
def factsHolds : Section13bFacts :=
  { tierhaltungEinkuenfte := true, alleMitgliederNr1 := true,
    vieheinheitenGrenzenNichtUeberschritten := true, betriebeHoechstens40Km := true }

/-- Trigger present, Nr. 1 and Nr. 3 fail (multiple failures). -/
def factsMultiFail : Section13bFacts :=
  { tierhaltungEinkuenfte := true, alleMitgliederNr1 := false,
    vieheinheitenGrenzenNichtUeberschritten := false, betriebeHoechstens40Km := false }

/-- Same as factsHolds, but only Nr. 1 fails. -/
def factsNrOneFail : Section13bFacts :=
  { tierhaltungEinkuenfte := true, alleMitgliederNr1 := false,
    vieheinheitenGrenzenNichtUeberschritten := true, betriebeHoechstens40Km := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section13bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section13bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section13bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 1 from met to unmet turns Holds into Negated. -/
theorem boundary_witness :
    section13bVerdict factsHolds = StatutoryVerdict.holds ∧
    section13bVerdict factsNrOneFail = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section13bFacts)
    (h : section13bVerdict f = StatutoryVerdict.holds) :
    f.tierhaltungEinkuenfte = true ∧ f.alleMitgliederNr1 = true ∧
    f.vieheinheitenGrenzenNichtUeberschritten = true ∧ f.betriebeHoechstens40Km = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger (f : Section13bFacts)
    (h : section13bVerdict f = StatutoryVerdict.silent) :
    f.tierhaltungEinkuenfte = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS13b
