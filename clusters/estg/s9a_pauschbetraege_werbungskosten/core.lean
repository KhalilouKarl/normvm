import NormVM.DeonticCore

-- EStG § 9a Satz 1 Nr. 1 Buchstabe a (Arbeitnehmer-Pauschbetrag): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS9a

open NormVM.DeonticCore

/-- Conditions of EStG § 9a Satz 1 Nr. 1 Buchstabe a as Boolean facts about one income item. -/
structure Section9aFacts where
  /-- Trigger: die Einnahmen sind Einnahmen aus nichtselbständiger Arbeit. -/
  employmentIncome : Bool
  /-- Buchstabe b: die Einnahmen sind Versorgungsbezüge im Sinne des § 19 Absatz 2. -/
  versorgungsbezuege : Bool
  /-- Satz 1: wenn nicht höhere Werbungskosten nachgewiesen werden. -/
  higherCostsProven : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the income is not employment income;
    Holds only when the income is not Versorgungsbezug and no higher costs are proven;
    otherwise Negated. -/
def section9aVerdict (f : Section9aFacts) : StatutoryVerdict :=
  if f.employmentIncome then
    (if !f.versorgungsbezuege && !f.higherCostsProven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Income that is not employment income: § 9a Satz 1 Nr. 1 Buchstabe a is not engaged. -/
def factsSilent : Section9aFacts :=
  { employmentIncome := false, versorgungsbezuege := false, higherCostsProven := false }

/-- Employment income, not Versorgungsbezug, no higher costs proven (all conditions met). -/
def factsHolds : Section9aFacts :=
  { employmentIncome := true, versorgungsbezuege := false, higherCostsProven := false }

/-- Same as factsHolds, but higher Werbungskosten are proven. -/
def factsHigherCosts : Section9aFacts :=
  { employmentIncome := true, versorgungsbezuege := false, higherCostsProven := true }

/-- Employment income with several conditions failing. -/
def factsMultiFail : Section9aFacts :=
  { employmentIncome := true, versorgungsbezuege := true, higherCostsProven := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section9aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section9aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section9aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the higher-costs element from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section9aVerdict factsHolds = StatutoryVerdict.holds ∧
    section9aVerdict factsHigherCosts = StatutoryVerdict.negated := by
  decide

/-- Holds forces employment income, the absence of Versorgungsbezug and the absence of proven higher costs. -/
theorem holds_requires_all_elements (f : Section9aFacts)
    (h : section9aVerdict f = StatutoryVerdict.holds) :
    f.employmentIncome = true ∧ f.versorgungsbezuege = false ∧
    f.higherCostsProven = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the income is not employment income. -/
theorem silent_requires_no_employment (f : Section9aFacts)
    (h : section9aVerdict f = StatutoryVerdict.silent) :
    f.employmentIncome = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS9a
