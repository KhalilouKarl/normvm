import NormVM.DeonticCore

-- EStG § 36a Abs. 1 Satz 1 (volle Anrechnung der Kapitalertragsteuer): condition elements.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS36a

open NormVM.DeonticCore

/-- Conditions of EStG § 36a Abs. 1 Satz 1 as Boolean facts about one capital-income item. -/
structure Section36aFacts where
  /-- Trigger: Kapitalerträge im Sinne des § 43 Absatz 1 Satz 1 Nummer 1a. -/
  capitalIncome1a : Bool
  /-- Satz 1 Nr. 1: ununterbrochen wirtschaftlicher Eigentümer während der Mindesthaltedauer. -/
  economicOwnerHoldingPeriod : Bool
  /-- Satz 1 Nr. 2: ununterbrochen das Mindestwertänderungsrisiko nach Absatz 3 getragen. -/
  minimumValueRiskBorne : Bool
  /-- Satz 1 Nr. 3: nicht verpflichtet, die Kapitalerträge anderen Personen zu vergüten. -/
  notObligedToPassOn : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the capital income is not of the § 43 Abs. 1 Satz 1 Nr. 1a kind;
    Holds only when every condition of Satz 1 holds; otherwise Negated. -/
def section36aVerdict (f : Section36aFacts) : StatutoryVerdict :=
  if f.capitalIncome1a then
    (if f.economicOwnerHoldingPeriod && f.minimumValueRiskBorne && f.notObligedToPassOn
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not capital income of the § 43 Abs. 1 Satz 1 Nr. 1a kind: § 36a Abs. 1 is not engaged. -/
def factsSilent : Section36aFacts :=
  { capitalIncome1a := false, economicOwnerHoldingPeriod := false,
    minimumValueRiskBorne := false, notObligedToPassOn := false }

/-- Capital income of the relevant kind, all three conditions of Satz 1 met. -/
def factsHolds : Section36aFacts :=
  { capitalIncome1a := true, economicOwnerHoldingPeriod := true,
    minimumValueRiskBorne := true, notObligedToPassOn := true }

/-- Same as factsHolds, but the taxpayer is obliged to pass the income on (Satz 1 Nr. 3 fails). -/
def factsPassOn : Section36aFacts :=
  { capitalIncome1a := true, economicOwnerHoldingPeriod := true,
    minimumValueRiskBorne := true, notObligedToPassOn := false }

/-- Relevant capital income with several conditions failing. -/
def factsMultiFail : Section36aFacts :=
  { capitalIncome1a := true, economicOwnerHoldingPeriod := false,
    minimumValueRiskBorne := false, notObligedToPassOn := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section36aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section36aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section36aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Satz 1 Nr. 3 from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section36aVerdict factsHolds = StatutoryVerdict.holds ∧
    section36aVerdict factsPassOn = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section36aFacts)
    (h : section36aVerdict f = StatutoryVerdict.holds) :
    f.capitalIncome1a = true ∧ f.economicOwnerHoldingPeriod = true ∧
    f.minimumValueRiskBorne = true ∧ f.notObligedToPassOn = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the capital income is not of the § 43 Abs. 1 Satz 1 Nr. 1a kind. -/
theorem silent_requires_no_trigger (f : Section36aFacts)
    (h : section36aVerdict f = StatutoryVerdict.silent) :
    f.capitalIncome1a = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS36a
