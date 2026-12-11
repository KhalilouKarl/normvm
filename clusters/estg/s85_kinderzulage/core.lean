import NormVM.DeonticCore

-- EStG § 85 Abs. 1 Satz 1, Satz 3 und Satz 4 (Kinderzulage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS85

open NormVM.DeonticCore

/-- Conditions of EStG § 85 Abs. 1 as Boolean facts about one child. -/
structure Section85Facts where
  /-- Trigger, Satz 1: für das Kind wird gegenüber dem Zulageberechtigten Kindergeld festgesetzt. -/
  kindergeldFestgesetzt : Bool
  /-- Satz 3: das Kindergeld wird für den Veranlagungszeitraum insgesamt zurückgefordert. -/
  kindergeldInsgesamtZurueckgefordert : Bool
  /-- Satz 4: mehrere Zulageberechtigte erhalten für dasselbe Kind Kindergeld. -/
  mehrereZulageberechtigte : Bool
  /-- Satz 4: dem Zulageberechtigten gegenüber ist für den ersten Anspruchszeitraum Kindergeld festgesetzt worden. -/
  ersterAnspruchszeitraumFestgesetzt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Kindergeld is festgesetzt for the child;
    Holds when Kindergeld is not reclaimed in full and, where several claimants exist,
    the claimant is the one with the first Anspruchszeitraum; otherwise Negated. -/
def section85Verdict (f : Section85Facts) : StatutoryVerdict :=
  if f.kindergeldFestgesetzt then
    (if !f.kindergeldInsgesamtZurueckgefordert
        && (!f.mehrereZulageberechtigte || f.ersterAnspruchszeitraumFestgesetzt)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Kindergeld festgesetzt for the child: § 85 Abs. 1 is not engaged. -/
def factsSilent : Section85Facts :=
  { kindergeldFestgesetzt := false, kindergeldInsgesamtZurueckgefordert := false,
    mehrereZulageberechtigte := false, ersterAnspruchszeitraumFestgesetzt := false }

/-- Single claimant, Kindergeld festgesetzt, not reclaimed (all conditions met). -/
def factsHolds : Section85Facts :=
  { kindergeldFestgesetzt := true, kindergeldInsgesamtZurueckgefordert := false,
    mehrereZulageberechtigte := false, ersterAnspruchszeitraumFestgesetzt := false }

/-- Several claimants for the same child, and this claimant is the one for the first
    Anspruchszeitraum (conditions met). -/
def factsMultiFirst : Section85Facts :=
  { kindergeldFestgesetzt := true, kindergeldInsgesamtZurueckgefordert := false,
    mehrereZulageberechtigte := true, ersterAnspruchszeitraumFestgesetzt := true }

/-- Several claimants, and this claimant is not the one for the first Anspruchszeitraum. -/
def factsMultiNotFirst : Section85Facts :=
  { kindergeldFestgesetzt := true, kindergeldInsgesamtZurueckgefordert := false,
    mehrereZulageberechtigte := true, ersterAnspruchszeitraumFestgesetzt := false }

/-- Kindergeld festgesetzt, but reclaimed in full for the Veranlagungszeitraum. -/
def factsZurueck : Section85Facts :=
  { kindergeldFestgesetzt := true, kindergeldInsgesamtZurueckgefordert := true,
    mehrereZulageberechtigte := false, ersterAnspruchszeitraumFestgesetzt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section85Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section85Verdict factsZurueck = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section85Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary, Satz 4: flipping only the multiple-claimant element from absent to present
    turns Holds into Negated when the claimant is not the first one. -/
theorem boundary_witness :
    section85Verdict factsHolds = StatutoryVerdict.holds ∧
    section85Verdict factsMultiNotFirst = StatutoryVerdict.negated := by
  decide

/-- Boundary, Satz 4: flipping only the first-Anspruchszeitraum element from present to absent
    turns Holds into Negated when several claimants exist. -/
theorem boundary_witness_first :
    section85Verdict factsMultiFirst = StatutoryVerdict.holds ∧
    section85Verdict factsMultiNotFirst = StatutoryVerdict.negated := by
  decide

/-- Holds forces Kindergeld festgesetzt, the absence of full reclaim, and, where several
    claimants exist, the first-Anspruchszeitraum element. -/
theorem holds_requires_all_elements (f : Section85Facts)
    (h : section85Verdict f = StatutoryVerdict.holds) :
    f.kindergeldFestgesetzt = true ∧ f.kindergeldInsgesamtZurueckgefordert = false ∧
    (f.mehrereZulageberechtigte = false ∨ f.ersterAnspruchszeitraumFestgesetzt = true) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no Kindergeld is festgesetzt for the child. -/
theorem silent_requires_trigger_absent (f : Section85Facts)
    (h : section85Verdict f = StatutoryVerdict.silent) :
    f.kindergeldFestgesetzt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS85
