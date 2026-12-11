import NormVM.DeonticCore

-- StGB § 67d Abs. 6 Satz 1 (Erledigung der Unterbringung in einem psychiatrischen Krankenhaus).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS67d

open NormVM.DeonticCore

/-- The three conditions of § 67d Abs. 6 Satz 1 as Boolean facts about one case. -/
structure Section67dFacts where
  /-- Trigger: Vollstreckung in einem psychiatrischen Krankenhaus hat begonnen. -/
  psychBegun : Bool
  /-- Das Gericht stellt fest. -/
  courtFinding : Bool
  /-- Voraussetzungen nicht mehr vorliegend, oder weitere Vollstreckung unverhältnismäßig. -/
  premisesGoneOrDisproportionate : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the placement has not begun in a psychiatric hospital;
    Holds only when the court finding and the premise test both hold; otherwise Negated. -/
def section67dVerdict (f : Section67dFacts) : StatutoryVerdict :=
  if f.psychBegun then
    (if f.courtFinding && f.premisesGoneOrDisproportionate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Placement not in a psychiatric hospital: § 67d Abs. 6 Satz 1 is not engaged. -/
def factsSilent : Section67dFacts :=
  { psychBegun := false, courtFinding := false, premisesGoneOrDisproportionate := false }

/-- Court finds nothing, no premise test met: Negated, trigger present. -/
def factsNoFinding : Section67dFacts :=
  { psychBegun := true, courtFinding := false, premisesGoneOrDisproportionate := false }

/-- Court finds, but neither premise gone nor disproportionate: Negated. -/
def factsNoPremise : Section67dFacts :=
  { psychBegun := true, courtFinding := true, premisesGoneOrDisproportionate := false }

/-- All three conditions present: Holds. -/
def factsHolds : Section67dFacts :=
  { psychBegun := true, courtFinding := true, premisesGoneOrDisproportionate := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section67dVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: trigger present, court finding absent. -/
theorem negated_witness : section67dVerdict factsNoFinding = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions present. -/
theorem holds_witness : section67dVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary witness: the two inputs differ only in the premise element,
    and the verdict flips from Holds to Negated. -/
theorem boundary_witness :
    section67dVerdict factsHolds = StatutoryVerdict.holds ∧
    section67dVerdict factsNoPremise = StatutoryVerdict.negated ∧
    factsHolds.courtFinding = factsNoPremise.courtFinding ∧
    factsHolds.psychBegun = factsNoPremise.psychBegun := by
  decide

/-- Holds forces every condition of § 67d Abs. 6 Satz 1. -/
theorem holds_requires_all_elements (f : Section67dFacts)
    (h : section67dVerdict f = StatutoryVerdict.holds) :
    f.psychBegun = true ∧ f.courtFinding = true ∧
    f.premisesGoneOrDisproportionate = true := by
  cases f with
  | mk p c q =>
    cases p <;> cases c <;> cases q <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section67dFacts)
    (h : section67dVerdict f = StatutoryVerdict.silent) :
    f.psychBegun = false := by
  cases f with
  | mk p c q =>
    cases p <;> cases c <;> cases q <;> revert h <;> decide

end NormVM.Clusters.StgbS67d
