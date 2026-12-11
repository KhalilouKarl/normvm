import NormVM.DeonticCore

-- VwGO § 91 Abs. 1 (Änderung der Klage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS91

open NormVM.DeonticCore

/-- Conditions of VwGO § 91 Abs. 1 as Boolean facts about one amendment of the action. -/
structure Section91Facts where
  /-- Trigger: eine Änderung der Klage liegt vor. -/
  klageAenderungVorliegt : Bool
  /-- Abs. 1, erste Alternative: die übrigen Beteiligten willigen ein. -/
  einwilligungUebrigeBeteiligte : Bool
  /-- Abs. 1, zweite Alternative: das Gericht hält die Änderung für sachdienlich. -/
  sachdienlichkeitGericht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no amendment of the action is at issue;
    Holds when the amendment is at issue and at least one alternative of Abs. 1 holds;
    otherwise Negated. -/
def section91Verdict (f : Section91Facts) : StatutoryVerdict :=
  if f.klageAenderungVorliegt then
    (if f.einwilligungUebrigeBeteiligte || f.sachdienlichkeitGericht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No amendment of the action: § 91 is not engaged. -/
def factsSilent : Section91Facts :=
  { klageAenderungVorliegt := false, einwilligungUebrigeBeteiligte := false,
    sachdienlichkeitGericht := false }

/-- Amendment at issue, consent of the other parties present, no finding of expedience. -/
def factsHolds : Section91Facts :=
  { klageAenderungVorliegt := true, einwilligungUebrigeBeteiligte := true,
    sachdienlichkeitGericht := false }

/-- Same amendment, but neither consent nor expedience. -/
def factsNegated : Section91Facts :=
  { klageAenderungVorliegt := true, einwilligungUebrigeBeteiligte := false,
    sachdienlichkeitGericht := false }

/-- Same as factsHolds, with the trigger flipped off. -/
def factsNoTrigger : Section91Facts :=
  { klageAenderungVorliegt := false, einwilligungUebrigeBeteiligte := true,
    sachdienlichkeitGericht := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section91Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section91Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section91Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the trigger from present to absent turns Holds into Silent. -/
theorem boundary_witness :
    section91Verdict factsHolds = StatutoryVerdict.holds ∧
    section91Verdict factsNoTrigger = StatutoryVerdict.silent := by
  decide

/-- Holds forces the trigger and at least one alternative of Abs. 1. -/
theorem holds_requires_all_elements (f : Section91Facts)
    (h : section91Verdict f = StatutoryVerdict.holds) :
    f.klageAenderungVorliegt = true ∧
    (f.einwilligungUebrigeBeteiligte = true ∨ f.sachdienlichkeitGericht = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no amendment of the action is at issue. -/
theorem silent_requires_no_amendment (f : Section91Facts)
    (h : section91Verdict f = StatutoryVerdict.silent) :
    f.klageAenderungVorliegt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS91
