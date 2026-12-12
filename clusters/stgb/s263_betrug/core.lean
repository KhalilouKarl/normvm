import NormVM.DeonticCore

-- StGB § 263 Abs. 1 (Betrug): formal definition test over four conditions.
-- Research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StgbS263

open NormVM.DeonticCore

/-- The four conditions of StGB § 263 Abs. 1 as Boolean facts about one conduct. -/
structure Section263Facts where
  /-- E1: in der Absicht, sich oder einem Dritten einen rechtswidrigen Vermögensvorteil zu verschaffen. -/
  intentUnlawfulGain : Bool
  /-- E2: durch Vorspiegelung falscher oder durch Entstellung oder Unterdrückung wahrer Tatsachen. -/
  deceptionAct : Bool
  /-- E3: einen Irrtum erregt oder unterhält. -/
  errorInduced : Bool
  /-- E4: das Vermögen eines anderen dadurch beschädigt. -/
  propertyDamage : Bool
  deriving DecidableEq, Repr

/-- Number of the four § 263 Abs. 1 conditions that hold (0 to 4). -/
def Section263Facts.satisfiedCount (f : Section263Facts) : Nat :=
  cond f.intentUnlawfulGain 1 0 + cond f.deceptionAct 1 0
    + cond f.errorInduced 1 0 + cond f.propertyDamage 1 0

/-- Three-valued § 263 Abs. 1 verdict. Silent when no deception act is present;
    Holds only when all four conditions hold; otherwise Negated. -/
def section263Verdict (f : Section263Facts) : StatutoryVerdict :=
  if f.deceptionAct then
    (if f.intentUnlawfulGain && f.deceptionAct && f.errorInduced && f.propertyDamage
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No deception act at all: § 263 is not engaged. -/
def factsSilent : Section263Facts :=
  { intentUnlawfulGain := false, deceptionAct := false, errorInduced := false,
    propertyDamage := false }

/-- Deception with the intent to gain, but no damage to property of another (3 of 4). -/
def factsNoDamage : Section263Facts :=
  { intentUnlawfulGain := true, deceptionAct := true, errorInduced := true,
    propertyDamage := false }

/-- All four conditions present (4 of 4). -/
def factsAll : Section263Facts :=
  { intentUnlawfulGain := true, deceptionAct := true, errorInduced := true,
    propertyDamage := true }

/-- Non-empty Silent witness: no deception act, so § 263 is not engaged. -/
theorem silent_witness : section263Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: deception and error without property damage. -/
theorem negated_witness : section263Verdict factsNoDamage = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions present. -/
theorem holds_witness : section263Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    adding the property damage flips Negated to Holds. -/
theorem boundary_witness :
    factsNoDamage.satisfiedCount = 3 ∧ factsAll.satisfiedCount = 4 ∧
    section263Verdict factsNoDamage = StatutoryVerdict.negated ∧
    section263Verdict factsAll = StatutoryVerdict.holds ∧
    factsAll.satisfiedCount = factsNoDamage.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 263 Abs. 1 condition. -/
theorem holds_requires_all_elements (f : Section263Facts)
    (h : section263Verdict f = StatutoryVerdict.holds) :
    f.intentUnlawfulGain = true ∧ f.deceptionAct = true ∧
    f.errorInduced = true ∧ f.propertyDamage = true := by
  cases f with
  | mk i d e p =>
    cases i <;> cases d <;> cases e <;> cases p <;> revert h <;> decide

/-- Silent is reached only when no deception act is present. -/
theorem silent_requires_no_deception (f : Section263Facts)
    (h : section263Verdict f = StatutoryVerdict.silent) :
    f.deceptionAct = false := by
  cases f with
  | mk i d e p =>
    cases i <;> cases d <;> cases e <;> cases p <;> revert h <;> decide

end NormVM.Clusters.StgbS263
