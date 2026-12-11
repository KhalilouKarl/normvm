import NormVM.DeonticCore

-- JGG § 3 Satz 1 (strafrechtliche Verantwortlichkeit Jugendlicher): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS3

open NormVM.DeonticCore

/-- The three elements of JGG § 3 Satz 1 as Boolean facts about one case. -/
structure Jgg3Facts where
  /-- Trigger: die Tat wurde von einem Jugendlichen begangen, auf den Satz 1 anzuwenden ist. -/
  jugendlicherTat : Bool
  /-- Zur Zeit der Tat nach sittlicher und geistiger Entwicklung reif genug, das Unrecht der Tat einzusehen. -/
  einsichtUnrecht : Bool
  /-- Zur Zeit der Tat nach sittlicher und geistiger Entwicklung reif genug, nach dieser Einsicht zu handeln. -/
  handelnNachEinsicht : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when both capacity
    conditions hold; otherwise Negated. -/
def jgg3Verdict (f : Jgg3Facts) : StatutoryVerdict :=
  if f.jugendlicherTat then
    (if f.einsichtUnrecht && f.handelnNachEinsicht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No juvenile act identified: the rule is not engaged. -/
def factsSilent : Jgg3Facts :=
  { jugendlicherTat := false, einsichtUnrecht := false, handelnNachEinsicht := false }

/-- Juvenile act, but the insight condition is not met. -/
def factsNoInsight : Jgg3Facts :=
  { jugendlicherTat := true, einsichtUnrecht := false, handelnNachEinsicht := true }

/-- Juvenile act, both capacity conditions met. -/
def factsHolds : Jgg3Facts :=
  { jugendlicherTat := true, einsichtUnrecht := true, handelnNachEinsicht := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: insight condition missing. -/
theorem negated_witness : jgg3Verdict factsNoInsight = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : jgg3Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the insight element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    jgg3Verdict factsHolds = StatutoryVerdict.holds ∧
    jgg3Verdict { factsHolds with einsichtUnrecht := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every element, including both capacity conditions. -/
theorem holds_requires_all_elements (f : Jgg3Facts)
    (h : jgg3Verdict f = StatutoryVerdict.holds) :
    f.jugendlicherTat = true ∧ f.einsichtUnrecht = true ∧
    f.handelnNachEinsicht = true := by
  cases f with
  | mk t e g =>
    cases t <;> cases e <;> cases g <;> revert h <;> decide

end NormVM.Clusters.JggS3
