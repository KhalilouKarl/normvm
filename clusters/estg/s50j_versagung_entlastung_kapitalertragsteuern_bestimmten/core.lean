import NormVM.DeonticCore

-- EStG § 50j Abs. 1 Satz 1 (Entlastung bei Abkommensbesteuerung unterhalb des Satzes des § 43a):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.EstgS50j

open NormVM.DeonticCore

/-- Conditions of EStG § 50j Abs. 1 Satz 1 as Boolean facts about one creditor and one capital income item. -/
structure Section50jFacts where
  /-- Trigger: Kapitalerträge nach einem Abkommen nicht oder nur nach einem niedrigeren Satz besteuert. -/
  treatyBelowDomesticRate : Bool
  /-- Nr. 1: während der Mindesthaltedauer ununterbrochen wirtschaftlicher Eigentümer. -/
  continuousBeneficialOwner : Bool
  /-- Nr. 2: während der Mindesthaltedauer ununterbrochen das Mindestwertänderungsrisiko tragen. -/
  continuousMinValueRisk : Bool
  /-- Nr. 3: nicht verpflichtet, die Kapitalerträge ganz oder überwiegend zu vergüten. -/
  notObligedToPassOn : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the treaty does not reduce the tax below the rate of § 43a;
    Holds only when all of Nr. 1 to Nr. 3 hold; otherwise Negated. -/
def section50jVerdict (f : Section50jFacts) : StatutoryVerdict :=
  if f.treatyBelowDomesticRate then
    (if f.continuousBeneficialOwner && f.continuousMinValueRisk && f.notObligedToPassOn
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No treaty reduction: § 50j Abs. 1 is not engaged. -/
def factsSilent : Section50jFacts :=
  { treatyBelowDomesticRate := false, continuousBeneficialOwner := false,
    continuousMinValueRisk := false, notObligedToPassOn := false }

/-- Treaty reduction and all of Nr. 1 to Nr. 3 met. -/
def factsHolds : Section50jFacts :=
  { treatyBelowDomesticRate := true, continuousBeneficialOwner := true,
    continuousMinValueRisk := true, notObligedToPassOn := true }

/-- Same as factsHolds, but the creditor is obliged to pass the income on (Nr. 3 fails). -/
def factsPassOn : Section50jFacts :=
  { treatyBelowDomesticRate := true, continuousBeneficialOwner := true,
    continuousMinValueRisk := true, notObligedToPassOn := false }

/-- Treaty reduction with several conditions failing. -/
def factsMultiFail : Section50jFacts :=
  { treatyBelowDomesticRate := true, continuousBeneficialOwner := false,
    continuousMinValueRisk := false, notObligedToPassOn := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section50jVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section50jVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section50jVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only Nr. 3 from met to failed turns Holds into Negated. -/
theorem boundary_witness :
    section50jVerdict factsHolds = StatutoryVerdict.holds ∧
    section50jVerdict factsPassOn = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every one of Nr. 1 to Nr. 3. -/
theorem holds_requires_all_elements (f : Section50jFacts)
    (h : section50jVerdict f = StatutoryVerdict.holds) :
    f.treatyBelowDomesticRate = true ∧ f.continuousBeneficialOwner = true ∧
    f.continuousMinValueRisk = true ∧ f.notObligedToPassOn = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS50j
