import NormVM.DeonticCore

-- EStG § 94 Abs. 3 (Mitteilung der schädlichen Verwendung an die Datenstelle der Rentenversicherungsträger): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS94

open NormVM.DeonticCore

/-- Conditions of EStG § 94 Abs. 3 as Boolean facts about one harmful use. -/
structure Section94Facts where
  /-- Trigger: die Mitteilung nach Absatz 1 Satz 2 erfolgt (Zeitpunkt der Mitteilung). -/
  mitteilungNachAbs1Satz2 : Bool
  /-- Satz 1: der zentralen Stelle liegt eine Meldung nach § 118 Absatz 1a SGB XII vor. -/
  meldung118Vorliegt : Bool
  /-- Satz 2: das Ausscheiden aus dem Hilfebezug wurde angezeigt (Ausnahme). -/
  ausscheidenAusHilfebezugAngezeigt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the Mitteilung nach Absatz 1 Satz 2 does not take place;
    Holds only when the Meldung is present and the Satz 2 exception is absent;
    otherwise Negated. -/
def section94Verdict (f : Section94Facts) : StatutoryVerdict :=
  if f.mitteilungNachAbs1Satz2 then
    (if f.meldung118Vorliegt && !f.ausscheidenAusHilfebezugAngezeigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Mitteilung nach Absatz 1 Satz 2: § 94 Abs. 3 is not engaged. -/
def factsSilent : Section94Facts :=
  { mitteilungNachAbs1Satz2 := false, meldung118Vorliegt := false,
    ausscheidenAusHilfebezugAngezeigt := false }

/-- Mitteilung takes place, the Meldung is present, no exit has been notified (all conditions met). -/
def factsHolds : Section94Facts :=
  { mitteilungNachAbs1Satz2 := true, meldung118Vorliegt := true,
    ausscheidenAusHilfebezugAngezeigt := false }

/-- Same as factsHolds, but the Satz 2 exception applies (Ausscheiden angezeigt). -/
def factsExcluded : Section94Facts :=
  { mitteilungNachAbs1Satz2 := true, meldung118Vorliegt := true,
    ausscheidenAusHilfebezugAngezeigt := true }

/-- Same as factsHolds, but no Meldung is present in the central office. -/
def factsNoMeldung : Section94Facts :=
  { mitteilungNachAbs1Satz2 := true, meldung118Vorliegt := false,
    ausscheidenAusHilfebezugAngezeigt := false }

/-- Mitteilung takes place, but neither the Meldung is present nor is the exception absent. -/
def factsMultiFail : Section94Facts :=
  { mitteilungNachAbs1Satz2 := true, meldung118Vorliegt := false,
    ausscheidenAusHilfebezugAngezeigt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section94Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section94Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section94Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Meldung from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section94Verdict factsHolds = StatutoryVerdict.holds ∧
    section94Verdict factsNoMeldung = StatutoryVerdict.negated := by
  decide

/-- Holds forces the Mitteilung, the Meldung and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section94Facts)
    (h : section94Verdict f = StatutoryVerdict.holds) :
    f.mitteilungNachAbs1Satz2 = true ∧ f.meldung118Vorliegt = true ∧
    f.ausscheidenAusHilfebezugAngezeigt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the Mitteilung nach Absatz 1 Satz 2 does not take place. -/
theorem silent_requires_no_trigger (f : Section94Facts)
    (h : section94Verdict f = StatutoryVerdict.silent) :
    f.mitteilungNachAbs1Satz2 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS94
