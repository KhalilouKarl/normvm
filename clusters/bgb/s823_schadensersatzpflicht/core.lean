import NormVM.DeonticCore

-- BGB § 823 Abs. 1 (Schadensersatzpflicht): formal elements and three-valued verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS823

open NormVM.DeonticCore

/-- The four elements of BGB § 823 Abs. 1 as Boolean facts about one event. -/
structure Section823Facts where
  /-- E1: das Leben, den Körper, die Gesundheit, die Freiheit, das Eigentum oder ein sonstiges Recht eines anderen wird verletzt. -/
  protectedInterestViolated : Bool
  /-- E2: die Verletzung erfolgt vorsätzlich oder fahrlässig. -/
  faultIntentOrNegligence : Bool
  /-- E3: die Verletzung erfolgt widerrechtlich. -/
  wrongful : Bool
  /-- E4: aus der Verletzung entsteht ein Schaden. -/
  damageArising : Bool
  deriving DecidableEq, Repr

/-- Number of the four § 823 Abs. 1 elements that hold (0 to 4). -/
def Section823Facts.satisfiedCount (f : Section823Facts) : Nat :=
  cond f.protectedInterestViolated 1 0 + cond f.faultIntentOrNegligence 1 0
    + cond f.wrongful 1 0 + cond f.damageArising 1 0

/-- Three-valued § 823 Abs. 1 verdict. Silent when no protected interest is violated;
    Holds only when all four elements hold; otherwise Negated. -/
def section823Verdict (f : Section823Facts) : StatutoryVerdict :=
  if f.protectedInterestViolated then
    (if f.faultIntentOrNegligence && f.wrongful && f.damageArising
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No violation of a protected interest: § 823 Abs. 1 is not engaged. -/
def factsSilent : Section823Facts :=
  { protectedInterestViolated := false, faultIntentOrNegligence := false,
    wrongful := false, damageArising := false }

/-- Violation without fault: three of four elements hold. -/
def factsNoFault : Section823Facts :=
  { protectedInterestViolated := true, faultIntentOrNegligence := false,
    wrongful := true, damageArising := true }

/-- Violation, fault, unlawfulness and damage: all four elements hold. -/
def factsAct : Section823Facts :=
  { protectedInterestViolated := true, faultIntentOrNegligence := true,
    wrongful := true, damageArising := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section823Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a violation without fault is not a Holds case. -/
theorem negated_witness : section823Verdict factsNoFault = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four elements hold. -/
theorem holds_witness : section823Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied elements:
    adding fault flips Negated to Holds. -/
theorem boundary_witness :
    factsNoFault.satisfiedCount = 3 ∧ factsAct.satisfiedCount = 4 ∧
    section823Verdict factsNoFault = StatutoryVerdict.negated ∧
    section823Verdict factsAct = StatutoryVerdict.holds ∧
    factsAct.satisfiedCount = factsNoFault.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 823 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section823Facts)
    (h : section823Verdict f = StatutoryVerdict.holds) :
    f.protectedInterestViolated = true ∧ f.faultIntentOrNegligence = true ∧
    f.wrongful = true ∧ f.damageArising = true := by
  cases f with
  | mk p v w d =>
    cases p <;> cases v <;> cases w <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no protected interest is violated. -/
theorem silent_requires_no_violation (f : Section823Facts)
    (h : section823Verdict f = StatutoryVerdict.silent) :
    f.protectedInterestViolated = false := by
  cases f with
  | mk p v w d =>
    cases p <;> cases v <;> cases w <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BgbS823
