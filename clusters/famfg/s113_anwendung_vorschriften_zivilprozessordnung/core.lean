import NormVM.DeonticCore

-- FamFG § 113 Abs. 1 Satz 1 (Ausschluss bestimmter ZPO-Vorschriften in Ehesachen und Familienstreitsachen).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS113

open NormVM.DeonticCore

/-- The three elements of FamFG § 113 Abs. 1 Satz 1 as Boolean facts about one proceeding and one provision. -/
structure Section113Facts where
  /-- E1: das Verfahren ist eine Ehesache. -/
  ehesache : Bool
  /-- E2: das Verfahren ist eine Familienstreitsache. -/
  familienstreitsache : Bool
  /-- E3: die Vorschrift gehört zu den in Abs. 1 Satz 1 genannten Vorschriften. -/
  vorschriftInAbs1Liste : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 113 Abs. 1 Satz 1 verdict. Silent when neither Ehesache nor Familienstreitsache;
    Holds only when the proceeding is in scope and the provision is listed; otherwise Negated. -/
def section113Verdict (f : Section113Facts) : StatutoryVerdict :=
  if f.ehesache || f.familienstreitsache then
    (if (f.ehesache || f.familienstreitsache) && f.vorschriftInAbs1Liste
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Neither Ehesache nor Familienstreitsache: the norm is not engaged. -/
def factsSilent : Section113Facts :=
  { ehesache := false, familienstreitsache := false, vorschriftInAbs1Liste := false }

/-- Engaged proceeding (Ehesache), but the provision is not one of the listed ones. -/
def factsNegated : Section113Facts :=
  { ehesache := true, familienstreitsache := false, vorschriftInAbs1Liste := false }

/-- Engaged proceeding (Ehesache) and a listed provision: the exclusion applies. -/
def factsHolds : Section113Facts :=
  { ehesache := true, familienstreitsache := false, vorschriftInAbs1Liste := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section113Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section113Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section113Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two facts differ only in E3 (listed provision),
    and that single flip moves the verdict from Negated to Holds. -/
theorem boundary_witness :
    factsNegated.ehesache = factsHolds.ehesache ∧
    factsNegated.familienstreitsache = factsHolds.familienstreitsache ∧
    factsNegated.vorschriftInAbs1Liste = false ∧
    factsHolds.vorschriftInAbs1Liste = true ∧
    section113Verdict factsNegated = StatutoryVerdict.negated ∧
    section113Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the scope element (E1 or E2) and the listed-provision element (E3). -/
theorem holds_requires_all_elements (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.holds) :
    (f.ehesache = true ∨ f.familienstreitsache = true) ∧ f.vorschriftInAbs1Liste = true := by
  cases f with
  | mk e fs l =>
    cases e <;> cases fs <;> cases l <;> revert h <;> decide

/-- Silent is reached only when neither Ehesache nor Familienstreitsache is present. -/
theorem silent_requires_no_scope (f : Section113Facts)
    (h : section113Verdict f = StatutoryVerdict.silent) :
    f.ehesache = false ∧ f.familienstreitsache = false := by
  cases f with
  | mk e fs l =>
    cases e <;> cases fs <;> cases l <;> revert h <;> decide

end NormVM.Clusters.FamfgS113
