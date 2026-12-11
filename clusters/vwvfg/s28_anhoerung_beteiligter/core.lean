import NormVM.DeonticCore

-- VwVfG § 28 Abs. 1 Satz 1 (Anhörungspflicht): formal test for one Verwaltungsakt.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS28

open NormVM.DeonticCore

/-- The three Abs. 1 conditions as Boolean facts about one planned measure. -/
structure Section28Facts where
  /-- Trigger: ein Verwaltungsakt wird erlassen. -/
  verwaltungsaktErlassen : Bool
  /-- Der Verwaltungsakt greift in Rechte ein. -/
  inRechteEingreifend : Bool
  /-- Die betroffene Person ist ein Beteiligter ("eines Beteiligten"). -/
  beteiligterBetroffen : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Verwaltungsakt is to be issued;
    Holds when the trigger and both further conditions hold; otherwise Negated. -/
def section28Verdict (f : Section28Facts) : StatutoryVerdict :=
  if f.verwaltungsaktErlassen then
    (if f.inRechteEingreifend && f.beteiligterBetroffen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Verwaltungsakt is to be issued: Abs. 1 is not engaged. -/
def factsSilent : Section28Facts :=
  { verwaltungsaktErlassen := false, inRechteEingreifend := false,
    beteiligterBetroffen := false }

/-- Verwaltungsakt without interference with rights (one element flipped from Holds). -/
def factsNegated : Section28Facts :=
  { verwaltungsaktErlassen := true, inRechteEingreifend := false,
    beteiligterBetroffen := true }

/-- Verwaltungsakt that interferes with the rights of a Beteiligter (all three hold). -/
def factsHolds : Section28Facts :=
  { verwaltungsaktErlassen := true, inRechteEingreifend := true,
    beteiligterBetroffen := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section28Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section28Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section28Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in `inRechteEingreifend`,
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    factsNegated.inRechteEingreifend = false ∧ factsHolds.inRechteEingreifend = true ∧
    factsNegated.beteiligterBetroffen = factsHolds.beteiligterBetroffen ∧
    factsNegated.verwaltungsaktErlassen = factsHolds.verwaltungsaktErlassen ∧
    section28Verdict factsNegated = StatutoryVerdict.negated ∧
    section28Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section28Facts)
    (h : section28Verdict f = StatutoryVerdict.holds) :
    f.verwaltungsaktErlassen = true ∧ f.inRechteEingreifend = true ∧
    f.beteiligterBetroffen = true := by
  cases f with
  | mk v i b =>
    cases v <;> cases i <;> cases b <;> revert h <;> decide

end NormVM.Clusters.VwvfgS28
