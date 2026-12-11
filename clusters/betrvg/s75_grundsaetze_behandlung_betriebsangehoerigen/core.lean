import NormVM.DeonticCore

-- BetrVG § 75 Abs. 1 (Benachteiligungsverbot): formal definition of the three elements.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS75

open NormVM.DeonticCore

/-- The three elements of BetrVG § 75 Abs. 1 as Boolean facts about one situation. -/
structure Section75Facts where
  /-- E1: die Person ist eine im Betrieb tätige Person. -/
  imBetriebTaetig : Bool
  /-- E2: eine Benachteiligung der Person liegt vor. -/
  benachteiligung : Bool
  /-- E3: die Benachteiligung erfolgt aus einem der in Abs. 1 genannten Gründe. -/
  geschuetzterGrund : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 75 Abs. 1 elements that hold (0 to 3). -/
def Section75Facts.satisfiedCount (f : Section75Facts) : Nat :=
  cond f.imBetriebTaetig 1 0 + cond f.benachteiligung 1 0 + cond f.geschuetzterGrund 1 0

/-- Three-valued verdict. Silent when the person is not acting in the establishment;
    Holds only when the disadvantage and its listed ground both hold; otherwise Negated. -/
def section75Verdict (f : Section75Facts) : StatutoryVerdict :=
  if f.imBetriebTaetig then
    (if f.benachteiligung && f.geschuetzterGrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Person outside the establishment: § 75 Abs. 1 is not engaged. -/
def factsSilent : Section75Facts :=
  { imBetriebTaetig := false, benachteiligung := true, geschuetzterGrund := true }

/-- Person in the establishment, disadvantage without a listed ground. -/
def factsNoGround : Section75Facts :=
  { imBetriebTaetig := true, benachteiligung := true, geschuetzterGrund := false }

/-- Person in the establishment, disadvantage on a listed ground (3 of 3). -/
def factsDiscrimination : Section75Facts :=
  { imBetriebTaetig := true, benachteiligung := true, geschuetzterGrund := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section75Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a disadvantage that is not based on a listed ground. -/
theorem negated_witness : section75Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a disadvantage based on a listed ground. -/
theorem holds_witness : section75Verdict factsDiscrimination = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 2 versus 3 satisfied elements:
    adding the listed ground flips Negated to Holds. -/
theorem boundary_witness :
    factsNoGround.satisfiedCount = 2 ∧ factsDiscrimination.satisfiedCount = 3 ∧
    section75Verdict factsNoGround = StatutoryVerdict.negated ∧
    section75Verdict factsDiscrimination = StatutoryVerdict.holds ∧
    factsDiscrimination.satisfiedCount = factsNoGround.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 75 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.holds) :
    f.imBetriebTaetig = true ∧ f.benachteiligung = true ∧ f.geschuetzterGrund = true := by
  cases f with
  | mk i b g =>
    cases i <;> cases b <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the person is not acting in the establishment. -/
theorem silent_requires_no_establishment (f : Section75Facts)
    (h : section75Verdict f = StatutoryVerdict.silent) :
    f.imBetriebTaetig = false := by
  cases f with
  | mk i b g =>
    cases i <;> cases b <;> cases g <;> revert h <;> decide

end NormVM.Clusters.BetrvgS75
