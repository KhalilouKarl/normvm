import NormVM.DeonticCore

-- KSchG § 1 Abs. 1 (Kündigungsschutz): formal test for the tenure gate and the sozial ungerechtfertigt condition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.KschgS1Sozialauswahl

open NormVM.DeonticCore

/-- Inputs for one cancellation of an employment relation. Tenure is in whole months (Int). -/
structure KschgS1Facts where
  /-- Scope gate: the cancellation is given by the employer to an Arbeitnehmer. -/
  cancellationOfEmployee : Bool
  /-- The employment relation existed without interruption in the same Betrieb or Unternehmen. -/
  uninterruptedSameEnterprise : Bool
  /-- Length of the employment relation in whole months, counted as in the slice. -/
  tenureMonths : Int
  /-- The cancellation is sozial ungerechtfertigt. -/
  sociallyUnjustified : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 1 Abs. 1 verdict. Silent when no cancellation of an Arbeitnehmer is in scope;
    Holds when the cancellation is rechtsunwirksam, i.e. the tenure gate is passed
    (more than six months, uninterrupted) and the cancellation is sozial ungerechtfertigt;
    otherwise Negated. -/
def kschgS1Verdict (f : KschgS1Facts) : StatutoryVerdict :=
  if f.cancellationOfEmployee then
    (if (f.uninterruptedSameEnterprise && (6 < f.tenureMonths) && f.sociallyUnjustified)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No cancellation of an Arbeitnehmer in scope: § 1 is not engaged. -/
def factsSilent : KschgS1Facts :=
  { cancellationOfEmployee := false, uninterruptedSameEnterprise := false,
    tenureMonths := 0, sociallyUnjustified := false }

/-- Tenure of exactly six months: not longer than six months, so the gate is not passed. -/
def factsAtSixMonths : KschgS1Facts :=
  { cancellationOfEmployee := true, uninterruptedSameEnterprise := true,
    tenureMonths := 6, sociallyUnjustified := true }

/-- Tenure of seven months, uninterrupted and sozial ungerechtfertigt: the gate is passed. -/
def factsAtSevenMonths : KschgS1Facts :=
  { cancellationOfEmployee := true, uninterruptedSameEnterprise := true,
    tenureMonths := 7, sociallyUnjustified := true }

/-- Tenure of three months: the gate is not passed. -/
def factsShortTenure : KschgS1Facts :=
  { cancellationOfEmployee := true, uninterruptedSameEnterprise := true,
    tenureMonths := 3, sociallyUnjustified := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : kschgS1Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: tenure of three months does not pass the six-month gate. -/
theorem negated_witness : kschgS1Verdict factsShortTenure = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: tenure of seven months, uninterrupted and sozial ungerechtfertigt. -/
theorem holds_witness : kschgS1Verdict factsAtSevenMonths = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at six versus seven months of tenure: one further month flips Negated to Holds. -/
theorem boundary_witness :
    factsAtSixMonths.tenureMonths = 6 ∧ factsAtSevenMonths.tenureMonths = 7 ∧
    kschgS1Verdict factsAtSixMonths = StatutoryVerdict.negated ∧
    kschgS1Verdict factsAtSevenMonths = StatutoryVerdict.holds ∧
    factsAtSevenMonths.tenureMonths = factsAtSixMonths.tenureMonths + 1 := by
  decide

end NormVM.Clusters.KschgS1Sozialauswahl
