import NormVM.DeonticCore

-- BUrlG § 3 Abs. 1 (gesetzlicher Mindesturlaub): formal test for the 24-workday annual minimum.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BurlgS3Mindesturlaub

open NormVM.DeonticCore

/-- Inputs for one employment relation and one leave year. Leave is counted in Werktage (Int). -/
structure BurlgS3Facts where
  /-- Scope gate: the employment relation is within the scope of the Bundesurlaubsgesetz. -/
  inScope : Bool
  /-- Annual leave granted for the year, in Werktage. -/
  annualLeaveDays : Int
  deriving DecidableEq, Repr

/-- Three-valued § 3 Abs. 1 verdict. Silent when outside scope;
    Holds when the annual leave is at least 24 Werktage; otherwise Negated. -/
def burlgS3Verdict (f : BurlgS3Facts) : StatutoryVerdict :=
  if f.inScope then
    (if 24 ≤ f.annualLeaveDays then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Outside scope: § 3 Abs. 1 is not engaged. -/
def factsSilent : BurlgS3Facts :=
  { inScope := false, annualLeaveDays := 0 }

/-- In scope with 20 Werktage: below the statutory minimum. -/
def factsBelow : BurlgS3Facts :=
  { inScope := true, annualLeaveDays := 20 }

/-- In scope with exactly 24 Werktage: the statutory minimum is met. -/
def factsAtMinimum : BurlgS3Facts :=
  { inScope := true, annualLeaveDays := 24 }

/-- Non-empty Silent witness. -/
theorem silent_witness : burlgS3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: 20 Werktage is below the 24-day minimum. -/
theorem negated_witness : burlgS3Verdict factsBelow = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: 24 Werktage meets the minimum. -/
theorem holds_witness : burlgS3Verdict factsAtMinimum = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 23 versus 24 Werktage: one further day flips Negated to Holds. -/
theorem boundary_witness :
    ({ inScope := true, annualLeaveDays := 23 } : BurlgS3Facts).annualLeaveDays = 23 ∧
    factsAtMinimum.annualLeaveDays = 24 ∧
    burlgS3Verdict { inScope := true, annualLeaveDays := 23 } = StatutoryVerdict.negated ∧
    burlgS3Verdict factsAtMinimum = StatutoryVerdict.holds ∧
    factsAtMinimum.annualLeaveDays = 23 + 1 := by
  decide

end NormVM.Clusters.BurlgS3Mindesturlaub
