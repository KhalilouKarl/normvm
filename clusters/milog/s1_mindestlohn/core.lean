import NormVM.DeonticCore

-- MiLoG § 1 Abs. 1 (Mindestlohn): formal entitlement test for the statutory minimum wage floor.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.MilogS1Mindestlohn

open NormVM.DeonticCore

/-- The statutory elements of MiLoG § 1 Abs. 1 as Boolean facts about one employment relation. -/
structure MilogS1Facts where
  /-- Scope gate: the person is an Arbeitnehmerin or ein Arbeitnehmer. -/
  isEmployee : Bool
  /-- Element: Zahlung des Arbeitsentgelts durch den Arbeitgeber. -/
  employerPaysWage : Bool
  /-- Element: Arbeitsentgelt mindestens in Höhe des Mindestlohns. -/
  wageAtLeastMinimum : Bool
  deriving DecidableEq, Repr

/-- Number of the two operative elements that hold (0 to 2). -/
def MilogS1Facts.satisfiedCount (f : MilogS1Facts) : Nat :=
  cond f.employerPaysWage 1 0 + cond f.wageAtLeastMinimum 1 0

/-- Three-valued § 1 Abs. 1 verdict. Silent when the person is not an Arbeitnehmer;
    Holds only when the employer pays and the wage is at least the minimum; otherwise Negated. -/
def milogS1Verdict (f : MilogS1Facts) : StatutoryVerdict :=
  if f.isEmployee then
    (if f.employerPaysWage && f.wageAtLeastMinimum then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Arbeitnehmer: § 1 Abs. 1 is not engaged. -/
def factsSilent : MilogS1Facts :=
  { isEmployee := false, employerPaysWage := false, wageAtLeastMinimum := false }

/-- Employee paid by the employer, but below the minimum wage: one element of two holds. -/
def factsBelow : MilogS1Facts :=
  { isEmployee := true, employerPaysWage := true, wageAtLeastMinimum := false }

/-- Employee paid by the employer at least the minimum wage: both elements hold. -/
def factsAtLeast : MilogS1Facts :=
  { isEmployee := true, employerPaysWage := true, wageAtLeastMinimum := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : milogS1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: wage below the statutory minimum. -/
theorem negated_witness : milogS1Verdict factsBelow = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: wage at least the statutory minimum. -/
theorem holds_witness : milogS1Verdict factsAtLeast = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 1 versus 2 satisfied elements: the wage element flips Negated to Holds. -/
theorem boundary_witness :
    factsBelow.satisfiedCount = 1 ∧ factsAtLeast.satisfiedCount = 2 ∧
    milogS1Verdict factsBelow = StatutoryVerdict.negated ∧
    milogS1Verdict factsAtLeast = StatutoryVerdict.holds ∧
    factsAtLeast.satisfiedCount = factsBelow.satisfiedCount + 1 := by
  decide

/-- Holds forces every operative element, including the minimum-wage element. -/
theorem holds_requires_all_elements (f : MilogS1Facts)
    (h : milogS1Verdict f = StatutoryVerdict.holds) :
    f.isEmployee = true ∧ f.employerPaysWage = true ∧ f.wageAtLeastMinimum = true := by
  cases f with
  | mk e p w =>
    cases e <;> cases p <;> cases w <;> revert h <;> decide

/-- Silent is reached only when the person is not an Arbeitnehmer. -/
theorem silent_requires_not_employee (f : MilogS1Facts)
    (h : milogS1Verdict f = StatutoryVerdict.silent) :
    f.isEmployee = false := by
  cases f with
  | mk e p w =>
    cases e <;> cases p <;> cases w <;> revert h <;> decide

end NormVM.Clusters.MilogS1Mindestlohn
