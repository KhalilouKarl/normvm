import NormVM.DeonticCore

-- TVG § 12a Abs. 1 Nr. 1 (arbeitnehmerähnliche Personen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TvgS12a

open NormVM.DeonticCore

/-- Conditions of TVG § 12a Abs. 1 Nr. 1 as Boolean facts about one person. -/
structure Section12aFacts where
  /-- Trigger: die Person ist auf Grund von Dienst- oder Werkverträgen für andere Personen tätig. -/
  contractWorkForOthers : Bool
  /-- Die Person ist wirtschaftlich abhängig und vergleichbar einem Arbeitnehmer sozial schutzbedürftig. -/
  economicallyDependentSociallyNeedy : Bool
  /-- Die geschuldeten Leistungen werden persönlich und im wesentlichen ohne Mitarbeit von Arbeitnehmern erbracht. -/
  servicesPersonalNoEmployees : Bool
  /-- Buchstabe a (überwiegend für eine Person tätig) oder Buchstabe b (mehr als die Hälfte des Entgelts von einer Person). -/
  dependentOnOnePerson : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no contract work for others;
    Holds only when every condition holds; otherwise Negated. -/
def section12aVerdict (f : Section12aFacts) : StatutoryVerdict :=
  if f.contractWorkForOthers then
    (if f.economicallyDependentSociallyNeedy && f.servicesPersonalNoEmployees
        && f.dependentOnOnePerson
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No contract work for others: § 12a Abs. 1 Nr. 1 is not engaged. -/
def factsSilent : Section12aFacts :=
  { contractWorkForOthers := false, economicallyDependentSociallyNeedy := false,
    servicesPersonalNoEmployees := false, dependentOnOnePerson := false }

/-- All conditions of Abs. 1 Nr. 1 met. -/
def factsHolds : Section12aFacts :=
  { contractWorkForOthers := true, economicallyDependentSociallyNeedy := true,
    servicesPersonalNoEmployees := true, dependentOnOnePerson := true }

/-- Same as factsHolds, but no dependence on one person (Buchstaben a and b both absent). -/
def factsNoDependence : Section12aFacts :=
  { contractWorkForOthers := true, economicallyDependentSociallyNeedy := true,
    servicesPersonalNoEmployees := true, dependentOnOnePerson := false }

/-- Contract work present, several conditions failing. -/
def factsMultiFail : Section12aFacts :=
  { contractWorkForOthers := true, economicallyDependentSociallyNeedy := false,
    servicesPersonalNoEmployees := false, dependentOnOnePerson := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section12aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section12aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section12aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the dependence on one person from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section12aVerdict factsHolds = StatutoryVerdict.holds ∧
    section12aVerdict factsNoDependence = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Nr. 1. -/
theorem holds_requires_all_elements (f : Section12aFacts)
    (h : section12aVerdict f = StatutoryVerdict.holds) :
    f.contractWorkForOthers = true ∧ f.economicallyDependentSociallyNeedy = true ∧
    f.servicesPersonalNoEmployees = true ∧ f.dependentOnOnePerson = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when there is no contract work for others. -/
theorem silent_requires_no_contract_work (f : Section12aFacts)
    (h : section12aVerdict f = StatutoryVerdict.silent) :
    f.contractWorkForOthers = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.TvgS12a
