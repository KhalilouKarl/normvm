import NormVM.DeonticCore

-- VwGO § 80b Abs. 1 Satz 1 (zweite Alternative): Ende der aufschiebenden Wirkung nach Abweisung
-- der Anfechtungsklage im ersten Rechtszug. Scientific research artifact. Provides no legal or
-- tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS80b

open NormVM.DeonticCore

/-- Conditions of VwGO § 80b Abs. 1 Satz 1 (zweite Alternative) and the exception in Satz 2 as
    Boolean facts about one suspensive effect. -/
structure Section80bFacts where
  /-- Trigger: die aufschiebende Wirkung des Widerspruchs und der Anfechtungsklage ist gegeben. -/
  suspensiveEffectPending : Bool
  /-- Satz 1: die Anfechtungsklage ist im ersten Rechtszug abgewiesen worden. -/
  klageAbgewiesenErsterRechtszug : Bool
  /-- Satz 1: drei Monate nach Ablauf der gesetzlichen Begründungsfrist des Rechtsmittels. -/
  dreiMonateNachBegruendungsfrist : Bool
  /-- Satz 2, Ausnahme: die Behörde hat die Vollziehung bis zur Unanfechtbarkeit ausgesetzt. -/
  vollziehungBisUnanfechtbarkeitAusgesetzt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no suspensive effect is in place; Holds only when the
    action was dismissed in the first instance, three months after the deadline for grounds
    of the appeal have passed, and the Satz 2 exception is absent; otherwise Negated. -/
def section80bVerdict (f : Section80bFacts) : StatutoryVerdict :=
  if f.suspensiveEffectPending then
    (if f.klageAbgewiesenErsterRechtszug && f.dreiMonateNachBegruendungsfrist
        && !f.vollziehungBisUnanfechtbarkeitAusgesetzt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No suspensive effect in place: § 80b Abs. 1 is not engaged. -/
def factsSilent : Section80bFacts :=
  { suspensiveEffectPending := false, klageAbgewiesenErsterRechtszug := false,
    dreiMonateNachBegruendungsfrist := false, vollziehungBisUnanfechtbarkeitAusgesetzt := false }

/-- Action dismissed in the first instance, three months after the deadline for grounds have
    passed, no authority suspension until finality (all conditions met). -/
def factsHolds : Section80bFacts :=
  { suspensiveEffectPending := true, klageAbgewiesenErsterRechtszug := true,
    dreiMonateNachBegruendungsfrist := true, vollziehungBisUnanfechtbarkeitAusgesetzt := false }

/-- Same as factsHolds, but the authority has suspended enforcement until finality. -/
def factsExcluded : Section80bFacts :=
  { suspensiveEffectPending := true, klageAbgewiesenErsterRechtszug := true,
    dreiMonateNachBegruendungsfrist := true, vollziehungBisUnanfechtbarkeitAusgesetzt := true }

/-- Same as factsHolds, but the three-month period has not yet passed. -/
def factsTooEarly : Section80bFacts :=
  { suspensiveEffectPending := true, klageAbgewiesenErsterRechtszug := true,
    dreiMonateNachBegruendungsfrist := false, vollziehungBisUnanfechtbarkeitAusgesetzt := false }

/-- Several conditions failing: action not dismissed, period not passed, exception present. -/
def factsMultiFail : Section80bFacts :=
  { suspensiveEffectPending := true, klageAbgewiesenErsterRechtszug := false,
    dreiMonateNachBegruendungsfrist := false, vollziehungBisUnanfechtbarkeitAusgesetzt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section80bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section80bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section80bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the three-month element from passed to not yet passed turns Holds
    into Negated. -/
theorem boundary_witness :
    section80bVerdict factsHolds = StatutoryVerdict.holds ∧
    section80bVerdict factsTooEarly = StatutoryVerdict.negated := by
  decide

/-- Holds forces every required condition and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section80bFacts)
    (h : section80bVerdict f = StatutoryVerdict.holds) :
    f.suspensiveEffectPending = true ∧ f.klageAbgewiesenErsterRechtszug = true ∧
    f.dreiMonateNachBegruendungsfrist = true ∧
    f.vollziehungBisUnanfechtbarkeitAusgesetzt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no suspensive effect is in place. -/
theorem silent_requires_no_suspensive_effect (f : Section80bFacts)
    (h : section80bVerdict f = StatutoryVerdict.silent) :
    f.suspensiveEffectPending = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwgoS80b
