import NormVM.DeonticCore

-- AVBFernwärmeV § 33 Abs. 2 Satz 1 und 2 (Einstellung der Versorgung bei anderen Zuwiderhandlungen):
-- formal condition test for the suspension rule. Scientific research artifact.
-- Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AvbfernwRmevS33

open NormVM.DeonticCore

/-- The three condition elements of AVBFernwärmeV § 33 Abs. 2 as Boolean facts about one case. -/
structure AvbfernwS33Facts where
  /-- Trigger: Kunde hat den allgemeinen Versorgungsbedingungen zuwidergehandelt, und zwar eine andere
      Zuwiderhandlung als die in Abs. 1 geregelten Fälle. -/
  andereZuwiderhandlung : Bool
  /-- Einstellung wurde angedroht und zwei Wochen nach Androhung sind verstrichen. -/
  fristVerstrichen : Bool
  /-- Ausnahme des Satzes 2: Darlegung unverhältnismäßiger Folgen und hinreichende Aussicht
      auf Erfüllung der Verpflichtungen. -/
  ausnahmeGreift : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the period has run and
    the exception does not apply; otherwise Negated. -/
def avbfernwS33Verdict (f : AvbfernwS33Facts) : StatutoryVerdict :=
  if f.andereZuwiderhandlung then
    (if f.fristVerstrichen && !f.ausnahmeGreift
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No contravention outside Abs. 1: the rule is not engaged. -/
def factsSilent : AvbfernwS33Facts :=
  { andereZuwiderhandlung := false, fristVerstrichen := false, ausnahmeGreift := false }

/-- Contravention present, but the period has not run: suspension not yet permitted. -/
def factsPeriodOpen : AvbfernwS33Facts :=
  { andereZuwiderhandlung := true, fristVerstrichen := false, ausnahmeGreift := false }

/-- Contravention present, period run, exception not applicable: all conditions met. -/
def factsHolds : AvbfernwS33Facts :=
  { andereZuwiderhandlung := true, fristVerstrichen := true, ausnahmeGreift := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : avbfernwS33Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: period has not run. -/
theorem negated_witness : avbfernwS33Verdict factsPeriodOpen = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : avbfernwS33Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the exception element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    avbfernwS33Verdict factsHolds = StatutoryVerdict.holds ∧
    avbfernwS33Verdict { factsHolds with ausnahmeGreift := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the elapsed period, and the absence of the exception. -/
theorem holds_requires_all_elements (f : AvbfernwS33Facts)
    (h : avbfernwS33Verdict f = StatutoryVerdict.holds) :
    f.andereZuwiderhandlung = true ∧ f.fristVerstrichen = true ∧
    f.ausnahmeGreift = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AvbfernwRmevS33
