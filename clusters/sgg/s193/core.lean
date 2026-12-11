import NormVM.DeonticCore

-- SGG § 193 Abs. 2 (Kostenbegriff): formal definition of Kosten by three conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS193

open NormVM.DeonticCore

/-- The three conditions of SGG § 193 Abs. 2 as Boolean facts about one expenditure. -/
structure Section193Facts where
  /-- Aufwendungen sind entstanden (trigger). -/
  expenditureIncurred : Bool
  /-- Entstanden bei einem Beteiligten (der Beteiligten). -/
  incurredByParty : Bool
  /-- Zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendig. -/
  necessaryForPursuit : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict on the § 193 Abs. 2 definition of Kosten.
    Silent when no expenditure is present; Holds only when all three conditions hold;
    otherwise Negated. -/
def section193Verdict (f : Section193Facts) : StatutoryVerdict :=
  if f.expenditureIncurred then
    (if f.incurredByParty && f.necessaryForPursuit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No expenditure at all: § 193 Abs. 2 is not engaged. -/
def factsSilent : Section193Facts :=
  { expenditureIncurred := false, incurredByParty := false, necessaryForPursuit := false }

/-- Expenditure incurred by a party, but not necessary for appropriate pursuit or defence (2 of 3). -/
def factsNotNecessary : Section193Facts :=
  { expenditureIncurred := true, incurredByParty := true, necessaryForPursuit := false }

/-- Expenditure incurred by a party and necessary for appropriate pursuit or defence (3 of 3). -/
def factsCost : Section193Facts :=
  { expenditureIncurred := true, incurredByParty := true, necessaryForPursuit := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section193Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: expenditure of a party that is not necessary. -/
theorem negated_witness : section193Verdict factsNotNecessary = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: necessary expenditure incurred by a party. -/
theorem holds_witness : section193Verdict factsCost = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in necessaryForPursuit,
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    factsNotNecessary.incurredByParty = factsCost.incurredByParty ∧
    factsNotNecessary.expenditureIncurred = factsCost.expenditureIncurred ∧
    section193Verdict factsNotNecessary = StatutoryVerdict.negated ∧
    section193Verdict factsCost = StatutoryVerdict.holds := by
  decide

/-- Holds forces every § 193 Abs. 2 condition. -/
theorem holds_requires_all_elements (f : Section193Facts)
    (h : section193Verdict f = StatutoryVerdict.holds) :
    f.expenditureIncurred = true ∧ f.incurredByParty = true ∧
    f.necessaryForPursuit = true := by
  cases f with
  | mk e p n =>
    cases e <;> cases p <;> cases n <;> revert h <;> decide

/-- Silent is reached only when no expenditure is present. -/
theorem silent_requires_no_expenditure (f : Section193Facts)
    (h : section193Verdict f = StatutoryVerdict.silent) :
    f.expenditureIncurred = false := by
  cases f with
  | mk e p n =>
    cases e <;> cases p <;> cases n <;> revert h <;> decide

end NormVM.Clusters.SggS193
