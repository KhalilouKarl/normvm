import NormVM.DeonticCore

-- BGB § 812 Abs. 1 Satz 1 (Herausgabeanspruch bei Leistungskondiktion und Nichtleistungskondiktion).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS812

open NormVM.DeonticCore

/-- The three elements of BGB § 812 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Section812Facts where
  /-- E1 (trigger): Wer ... etwas erlangt. -/
  etwasErlangt : Bool
  /-- E2: durch die Leistung eines anderen oder in sonstiger Weise auf dessen Kosten. -/
  aufKostenDesAnderen : Bool
  /-- E3: ohne rechtlichen Grund. -/
  ohneRechtlichenGrund : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 812 Abs. 1 Satz 1 elements that hold (0 to 3). -/
def Section812Facts.satisfiedCount (f : Section812Facts) : Nat :=
  cond f.etwasErlangt 1 0 + cond f.aufKostenDesAnderen 1 0 + cond f.ohneRechtlichenGrund 1 0

/-- Three-valued verdict. Silent when nothing is obtained (E1 fails);
    Holds only when E1, E2 and E3 all hold; otherwise Negated. -/
def section812Verdict (f : Section812Facts) : StatutoryVerdict :=
  if f.etwasErlangt then
    (if f.aufKostenDesAnderen && f.ohneRechtlichenGrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Nothing obtained: § 812 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section812Facts :=
  { etwasErlangt := false, aufKostenDesAnderen := true, ohneRechtlichenGrund := true }

/-- Obtained at the expense of another, but with legal ground (E3 fails). -/
def factsWithGround : Section812Facts :=
  { etwasErlangt := true, aufKostenDesAnderen := true, ohneRechtlichenGrund := false }

/-- Obtained without legal ground, but not at the expense of the claimant (E2 fails). -/
def factsNotAtExpense : Section812Facts :=
  { etwasErlangt := true, aufKostenDesAnderen := false, ohneRechtlichenGrund := true }

/-- All three elements hold. -/
def factsHolds : Section812Facts :=
  { etwasErlangt := true, aufKostenDesAnderen := true, ohneRechtlichenGrund := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section812Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: obtained at expense, but with legal ground. -/
theorem negated_witness : section812Verdict factsWithGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : section812Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E3 (ohne rechtlichen Grund);
    flipping E3 from true to false moves the verdict from Holds to Negated. -/
theorem boundary_witness :
    factsHolds.satisfiedCount = 3 ∧ factsWithGround.satisfiedCount = 2 ∧
    section812Verdict factsHolds = StatutoryVerdict.holds ∧
    section812Verdict factsWithGround = StatutoryVerdict.negated ∧
    factsWithGround.satisfiedCount = factsHolds.satisfiedCount - 1 := by
  decide

/-- Holds forces every § 812 Abs. 1 Satz 1 element. -/
theorem holds_requires_all_elements (f : Section812Facts)
    (h : section812Verdict f = StatutoryVerdict.holds) :
    f.etwasErlangt = true ∧ f.aufKostenDesAnderen = true ∧
    f.ohneRechtlichenGrund = true := by
  cases f with
  | mk e a g =>
    cases e <;> cases a <;> cases g <;> revert h <;> decide

/-- Silent is reached only when E1 (etwas erlangt) fails. -/
theorem silent_requires_no_trigger (f : Section812Facts)
    (h : section812Verdict f = StatutoryVerdict.silent) :
    f.etwasErlangt = false := by
  cases f with
  | mk e a g =>
    cases e <;> cases a <;> cases g <;> revert h <;> decide

end NormVM.Clusters.BgbS812
