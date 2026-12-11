import NormVM.DeonticCore

-- FGO § 135 Abs. 1 Satz 1 (Kostenlast des unterliegenden Beteiligten): formal test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS135

open NormVM.DeonticCore

/-- The two Abs. 1 Satz 1 elements as Boolean facts about one participant. -/
structure Section135Facts where
  /-- Beteiligter des Verfahrens (trigger). -/
  beteiligter : Bool
  /-- Unterliegender Teil (holds condition). -/
  unterliegend : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 135 Abs. 1 verdict. Silent when not a Beteiligter;
    Holds only when the Beteiligte is unterliegend; otherwise Negated. -/
def section135Verdict (f : Section135Facts) : StatutoryVerdict :=
  if f.beteiligter then
    (if f.unterliegend then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a Beteiligter: § 135 Abs. 1 is not engaged. -/
def factsSilent : Section135Facts :=
  { beteiligter := false, unterliegend := false }

/-- Beteiligter who is not the losing party. -/
def factsNotLosing : Section135Facts :=
  { beteiligter := true, unterliegend := false }

/-- Beteiligter who is the losing party. -/
def factsLosing : Section135Facts :=
  { beteiligter := true, unterliegend := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section135Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a Beteiligter who is not the losing party. -/
theorem negated_witness : section135Verdict factsNotLosing = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a Beteiligter who is the losing party. -/
theorem holds_witness : section135Verdict factsLosing = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in `unterliegend`, and the verdict flips
    from Negated to Holds. -/
theorem boundary_witness :
    factsNotLosing.beteiligter = factsLosing.beteiligter ∧
    factsNotLosing.unterliegend = false ∧ factsLosing.unterliegend = true ∧
    section135Verdict factsNotLosing = StatutoryVerdict.negated ∧
    section135Verdict factsLosing = StatutoryVerdict.holds := by
  decide

/-- Holds forces both elements. -/
theorem holds_requires_all_elements (f : Section135Facts)
    (h : section135Verdict f = StatutoryVerdict.holds) :
    f.beteiligter = true ∧ f.unterliegend = true := by
  cases f with
  | mk b u =>
    cases b <;> cases u <;> revert h <;> decide

/-- Silent is reached only when the trigger element is false. -/
theorem silent_requires_not_beteiligter (f : Section135Facts)
    (h : section135Verdict f = StatutoryVerdict.silent) :
    f.beteiligter = false := by
  cases f with
  | mk b u =>
    cases b <;> cases u <;> revert h <;> decide

end NormVM.Clusters.FgoS135
