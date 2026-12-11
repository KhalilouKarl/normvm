import NormVM.DeonticCore

-- JGG § 16a Abs. 1 (Jugendarrest neben Jugendstrafe): formal condition test for the rule.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS16a

open NormVM.DeonticCore

/-- The four elements of JGG § 16a Abs. 1 as Boolean facts about one case. -/
structure Jgg16aFacts where
  /-- Trigger: Verhängung oder Vollstreckung der Jugendstrafe wird zur Bewährung ausgesetzt. -/
  jugendstrafeAusgesetzt : Bool
  /-- Nr. 1: Jugendarrest ist geboten, um die Verantwortlichkeit für das Unrecht zu verdeutlichen. -/
  nr1Verantwortlichkeit : Bool
  /-- Nr. 2: Jugendarrest ist geboten, um aus einem schädlichen Lebensumfeld herauszunehmen. -/
  nr2Herausnahme : Bool
  /-- Nr. 3: Jugendarrest ist geboten, um eine nachdrücklichere erzieherische Einwirkung zu erreichen. -/
  nr3ErzieherischeEinwirkung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when at least one of the
    alternatives Nr. 1 to Nr. 3 is met; otherwise Negated. -/
def jgg16aVerdict (f : Jgg16aFacts) : StatutoryVerdict :=
  if f.jugendstrafeAusgesetzt then
    (if f.nr1Verantwortlichkeit || f.nr2Herausnahme || f.nr3ErzieherischeEinwirkung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No suspended youth sentence: the rule is not engaged. -/
def factsSilent : Jgg16aFacts :=
  { jugendstrafeAusgesetzt := false, nr1Verantwortlichkeit := false,
    nr2Herausnahme := false, nr3ErzieherischeEinwirkung := false }

/-- Suspended youth sentence, but none of the alternatives Nr. 1 to Nr. 3 is met. -/
def factsNoAlternative : Jgg16aFacts :=
  { jugendstrafeAusgesetzt := true, nr1Verantwortlichkeit := false,
    nr2Herausnahme := false, nr3ErzieherischeEinwirkung := false }

/-- Suspended youth sentence and the Nr. 1 alternative met. -/
def factsHolds : Jgg16aFacts :=
  { jugendstrafeAusgesetzt := true, nr1Verantwortlichkeit := true,
    nr2Herausnahme := false, nr3ErzieherischeEinwirkung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg16aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: trigger present, no alternative met. -/
theorem negated_witness : jgg16aVerdict factsNoAlternative = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: trigger present, Nr. 1 met. -/
theorem holds_witness : jgg16aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the Nr. 1 element from true to false flips Holds to Negated. -/
theorem boundary_witness :
    jgg16aVerdict factsHolds = StatutoryVerdict.holds ∧
    jgg16aVerdict { factsHolds with nr1Verantwortlichkeit := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the alternatives Nr. 1 to Nr. 3. -/
theorem holds_requires_trigger_and_alternative (f : Jgg16aFacts)
    (h : jgg16aVerdict f = StatutoryVerdict.holds) :
    f.jugendstrafeAusgesetzt = true ∧
    (f.nr1Verantwortlichkeit = true ∨ f.nr2Herausnahme = true ∨
      f.nr3ErzieherischeEinwirkung = true) := by
  cases f with
  | mk t a b c =>
    cases t <;> cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.JggS16a
