import NormVM.DeonticCore

-- MiLoG § 1 Abs. 1 (Mindestlohn): formal entitlement test for the statutory minimum wage floor.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.
-- The minimum wage amount is supplied by the caller (it is set outside this slice).
-- All numeric values in this file other than the rule itself are illustrative test values.

namespace NormVM.Clusters.MilogS1Mindestlohn

open NormVM.DeonticCore

/-- The statutory elements of MiLoG § 1 Abs. 1 about one employment relation.
    Monetary amounts are in EUR cents. -/
structure MilogS1Facts where
  /-- Scope gate: the person is an Arbeitnehmerin or ein Arbeitnehmer. -/
  isEmployee : Bool
  /-- Element E1: Zahlung des Arbeitsentgelts durch den Arbeitgeber. -/
  employerPaysWage : Bool
  /-- Arbeitsentgelt paid, in EUR cents (the measurement rule is not in this slice). -/
  hourlyWageCents : Int
  /-- Mindestlohn supplied by the caller, in EUR cents. Set outside this slice. -/
  minimumWageCents : Int
  deriving DecidableEq, Repr

/-- Three-valued § 1 Abs. 1 verdict. Silent when the person is not an Arbeitnehmer;
    Holds only when the employer pays and the wage is at least the minimum
    (minimumWageCents ≤ hourlyWageCents); otherwise Negated. -/
def milogS1Verdict (f : MilogS1Facts) : StatutoryVerdict :=
  if f.isEmployee then
    (if f.employerPaysWage && decide (f.minimumWageCents ≤ f.hourlyWageCents) then
       StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an Arbeitnehmer: § 1 Abs. 1 is not engaged. -/
def factsSilent : MilogS1Facts :=
  { isEmployee := false, employerPaysWage := false,
    hourlyWageCents := 0, minimumWageCents := 1000 }

/-- Employee paid by the employer, 999 cents against an illustrative minimum of 1000 cents.
    The 1000 is an arbitrary test value, not the statutory amount. -/
def factsBelow : MilogS1Facts :=
  { isEmployee := true, employerPaysWage := true,
    hourlyWageCents := 999, minimumWageCents := 1000 }

/-- Employee paid by the employer, 1000 cents against an illustrative minimum of 1000 cents.
    The 1000 is an arbitrary test value, not the statutory amount. -/
def factsAtLeast : MilogS1Facts :=
  { isEmployee := true, employerPaysWage := true,
    hourlyWageCents := 1000, minimumWageCents := 1000 }

/-- Non-empty Silent witness. -/
theorem silent_witness : milogS1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: wage below the minimum (999 versus an illustrative 1000 cents). -/
theorem negated_witness : milogS1Verdict factsBelow = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: wage at least the minimum (1000 versus an illustrative 1000 cents). -/
theorem holds_witness : milogS1Verdict factsAtLeast = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the hourly wage moves from 999 to 1000 cents (adjacent values),
    with the minimum fixed at the illustrative 1000 cents, and the verdict flips
    from Negated to Holds. -/
theorem boundary_witness :
    factsBelow.hourlyWageCents + 1 = factsAtLeast.hourlyWageCents ∧
    factsBelow.minimumWageCents = factsAtLeast.minimumWageCents ∧
    milogS1Verdict factsBelow = StatutoryVerdict.negated ∧
    milogS1Verdict factsAtLeast = StatutoryVerdict.holds := by
  decide

/-- Holds forces every operative element: scope gate, employer payment and the wage comparison. -/
theorem holds_requires_all_elements (f : MilogS1Facts)
    (h : milogS1Verdict f = StatutoryVerdict.holds) :
    f.isEmployee = true ∧ f.employerPaysWage = true ∧
      f.minimumWageCents ≤ f.hourlyWageCents := by
  have h' : (if f.isEmployee then
      (if f.employerPaysWage && decide (f.minimumWageCents ≤ f.hourlyWageCents) then
         StatutoryVerdict.holds
       else StatutoryVerdict.negated)
    else StatutoryVerdict.silent) = StatutoryVerdict.holds := h
  split at h'
  · rename_i he
    split at h'
    · rename_i hc
      have hb := (Bool.and_eq_true _ _).mp hc
      exact ⟨he, hb.1, of_decide_eq_true hb.2⟩
    · cases h'
  · cases h'

/-- Silent is reached only when the person is not an Arbeitnehmer. -/
theorem silent_requires_not_employee (f : MilogS1Facts)
    (h : milogS1Verdict f = StatutoryVerdict.silent) :
    f.isEmployee = false := by
  have h' : (if f.isEmployee then
      (if f.employerPaysWage && decide (f.minimumWageCents ≤ f.hourlyWageCents) then
         StatutoryVerdict.holds
       else StatutoryVerdict.negated)
    else StatutoryVerdict.silent) = StatutoryVerdict.silent := h
  split at h'
  · split at h' <;> cases h'
  · rename_i hn
    exact Bool.eq_false_iff.mpr hn

end NormVM.Clusters.MilogS1Mindestlohn
