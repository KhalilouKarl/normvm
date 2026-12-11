import NormVM.DeonticCore

-- SGB 6 § 235 Abs. 1 (Regelaltersrente, Geburtsjahrgang und Altersuntergrenze 65).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SgbSixS235Regelaltersgrenze

open NormVM.DeonticCore

/-- Boolean and integer facts of SGB 6 § 235 Abs. 1 about one insured person. -/
structure Sgb6S235Facts where
  /-- Gate: Versicherte, die vor dem 1. Januar 1964 geboren sind. -/
  bornBefore1964 : Bool
  /-- E1: die Regelaltersgrenze erreicht (Nr. 1), taken as an input. -/
  regelaltersgrenzeReached : Bool
  /-- E2: die allgemeine Wartezeit erfüllt (Nr. 2). -/
  wartezeitFulfilled : Bool
  /-- Completed years of age. -/
  ageYears : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the 1964 cohort gate fails.
    Holds when E1, E2 and the age floor of 65 years all hold.
    Negated when the gate holds but E1, E2 or the age floor fails. -/
def sgb6S235Verdict (f : Sgb6S235Facts) : StatutoryVerdict :=
  if f.bornBefore1964 then
    (if f.regelaltersgrenzeReached && f.wartezeitFulfilled && decide (65 ≤ f.ageYears)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

/-- Not in the 1964 cohort gate: § 235 Abs. 1 is not engaged. -/
def factsSilent : Sgb6S235Facts :=
  { bornBefore1964 := false, regelaltersgrenzeReached := false,
    wartezeitFulfilled := false, ageYears := 30 }

/-- Cohort gate met, E1 and E2 hold, but completed age is 64 (below the floor). -/
def factsNegated : Sgb6S235Facts :=
  { bornBefore1964 := true, regelaltersgrenzeReached := true,
    wartezeitFulfilled := true, ageYears := 64 }

/-- Cohort gate met, E1 and E2 hold, and completed age is 65. -/
def factsHolds : Sgb6S235Facts :=
  { bornBefore1964 := true, regelaltersgrenzeReached := true,
    wartezeitFulfilled := true, ageYears := 65 }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb6S235Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: completed age 64, below the 65 floor. -/
theorem negated_witness : sgb6S235Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: completed age 65 with E1 and E2. -/
theorem holds_witness : sgb6S235Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 64 versus 65 completed years:
    one more year of age flips Negated to Holds, all other inputs fixed. -/
theorem boundary_witness :
    factsNegated.ageYears = 64 ∧ factsHolds.ageYears = 65 ∧
    sgb6S235Verdict factsNegated = StatutoryVerdict.negated ∧
    sgb6S235Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.ageYears = factsNegated.ageYears + 1 := by
  decide

end NormVM.Clusters.SgbSixS235Regelaltersgrenze
