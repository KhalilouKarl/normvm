import NormVM.DeonticCore

-- StPO § 170 Abs. 2 Satz 2: Benachrichtigung des Beschuldigten bei Einstellung.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS170

open NormVM.DeonticCore

/-- The three conditions of StPO § 170 Abs. 2 Satz 2 as Boolean facts. -/
structure Facts where
  /-- Die Ermittlungen bieten keinen genügenden Anlaß (Abs. 2 Satz 1, Andernfalls). -/
  ermittlungenOhneGenuegendenAnlass : Bool
  /-- Beschuldigter als solcher vernommen worden oder Haftbefehl gegen ihn erlassen. -/
  beschuldigterVernommenOderHaftbefehl : Bool
  /-- Beschuldigter hat um einen Bescheid gebeten oder besonderes Interesse ersichtlich. -/
  bescheidErbetenOderInteresse : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the Einstellung case does not arise;
    Holds when an alternative group applies; otherwise Negated. -/
def stpoVerdict (f : Facts) : StatutoryVerdict :=
  if f.ermittlungenOhneGenuegendenAnlass then
    (if f.beschuldigterVernommenOderHaftbefehl || f.bescheidErbetenOderInteresse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Einstellung case does not arise: sufficient grounds exist. -/
def factsSilent : Facts :=
  { ermittlungenOhneGenuegendenAnlass := false,
    beschuldigterVernommenOderHaftbefehl := false,
    bescheidErbetenOderInteresse := false }

/-- Einstellung, but the accused was not heard, no warrant, no request, no interest. -/
def factsNeither : Facts :=
  { ermittlungenOhneGenuegendenAnlass := true,
    beschuldigterVernommenOderHaftbefehl := false,
    bescheidErbetenOderInteresse := false }

/-- Einstellung, and the accused was heard as such. -/
def factsVernehmung : Facts :=
  { ermittlungenOhneGenuegendenAnlass := true,
    beschuldigterVernommenOderHaftbefehl := true,
    bescheidErbetenOderInteresse := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : stpoVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : stpoVerdict factsNeither = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : stpoVerdict factsVernehmung = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in the vernehmung/Haftbefehl element,
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    factsVernehmung.ermittlungenOhneGenuegendenAnlass = factsNeither.ermittlungenOhneGenuegendenAnlass ∧
    factsVernehmung.bescheidErbetenOderInteresse = factsNeither.bescheidErbetenOderInteresse ∧
    stpoVerdict factsNeither = StatutoryVerdict.negated ∧
    stpoVerdict factsVernehmung = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one alternative group. -/
theorem holds_requires_trigger_and_alternative (f : Facts)
    (h : stpoVerdict f = StatutoryVerdict.holds) :
    f.ermittlungenOhneGenuegendenAnlass = true ∧
    (f.beschuldigterVernommenOderHaftbefehl = true ∨ f.bescheidErbetenOderInteresse = true) := by
  cases f with
  | mk t a b =>
    cases t <;> cases a <;> cases b <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Facts)
    (h : stpoVerdict f = StatutoryVerdict.silent) :
    f.ermittlungenOhneGenuegendenAnlass = false := by
  cases f with
  | mk t a b =>
    cases t <;> cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.StpoS170
