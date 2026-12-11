import NormVM.DeonticCore

-- SGB 5 § 5 Abs. 1 Nr. 1 und Nr. 2 (Versicherungspflicht): scope test for the visible categories.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SgbFiveS5Versicherungspflicht

open NormVM.DeonticCore

/-- The four visible elements of SGB 5 § 5 Abs. 1 Nr. 1 and Nr. 2 as Boolean facts about one person. -/
structure Sgb5S5Facts where
  /-- E1: Arbeiter, Angestellte und zu ihrer Berufsausbildung Beschäftigte (Nr. 1). -/
  employedWorker : Bool
  /-- E2: gegen Arbeitsentgelt beschäftigt (Nr. 1). -/
  paidForRemuneration : Bool
  /-- E3: Arbeitslosengeld nach dem Dritten Buch beziehen (Nr. 2). -/
  unemploymentBenefitReceipt : Bool
  /-- E4: nur deshalb nicht beziehen, weil der Anspruch wegen einer Sperrzeit (§ 159 des Dritten Buches)
      oder wegen einer Urlaubsabgeltung (§ 157 Absatz 2 des Dritten Buches) ruht (Nr. 2). -/
  benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung : Bool
  deriving DecidableEq, Repr

/-- Number of the four visible elements that hold (0 to 4). -/
def Sgb5S5Facts.satisfiedCount (f : Sgb5S5Facts) : Nat :=
  cond f.employedWorker 1 0 + cond f.paidForRemuneration 1 0 + cond f.unemploymentBenefitReceipt 1 0
    + cond f.benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung 1 0

/-- Three-valued verdict. Holds when E3 holds, or when E4 holds (Nr. 2 covers both), or when E1 and E2 both hold.
    Negated when E1 holds, E2 fails, and neither E3 nor E4 holds (employed but not against Arbeitsentgelt).
    Silent when E1, E3 and E4 all fail. -/
def sgb5S5Verdict (f : Sgb5S5Facts) : StatutoryVerdict :=
  if f.unemploymentBenefitReceipt || f.benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung then
    StatutoryVerdict.holds
  else if f.employedWorker then
    (if f.paidForRemuneration then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

/-- No visible category engaged: the list does not place the person in scope. -/
def factsSilent : Sgb5S5Facts :=
  { employedWorker := false, paidForRemuneration := false,
    unemploymentBenefitReceipt := false, benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung := false }

/-- Employed worker, but not against Arbeitsentgelt and no Arbeitslosengeld receipt (1 of 4). -/
def factsNegated : Sgb5S5Facts :=
  { employedWorker := true, paidForRemuneration := false,
    unemploymentBenefitReceipt := false, benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung := false }

/-- Employed worker against Arbeitsentgelt (2 of 4). -/
def factsHolds : Sgb5S5Facts :=
  { employedWorker := true, paidForRemuneration := true,
    unemploymentBenefitReceipt := false, benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung := false }

/-- Not receiving Arbeitslosengeld only because the claim is suspended by a Sperrzeit or an
    Urlaubsabgeltung; no employment element holds (1 of 4). -/
def factsSuspended : Sgb5S5Facts :=
  { employedWorker := false, paidForRemuneration := false,
    unemploymentBenefitReceipt := false, benefitSuspendedOnlyBySperrzeitOrUrlaubsabgeltung := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb5S5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: employed, but not against Arbeitsentgelt. -/
theorem negated_witness : sgb5S5Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: employed worker against Arbeitsentgelt. -/
theorem holds_witness : sgb5S5Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Holds witness for the suspension alternative (E4 alone, no employment element). -/
theorem suspension_holds_witness : sgb5S5Verdict factsSuspended = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 1 versus 2 satisfied elements:
    adding the remuneration element flips Negated to Holds. -/
theorem boundary_witness :
    factsNegated.satisfiedCount = 1 ∧ factsHolds.satisfiedCount = 2 ∧
    sgb5S5Verdict factsNegated = StatutoryVerdict.negated ∧
    sgb5S5Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.satisfiedCount = factsNegated.satisfiedCount + 1 := by
  decide

/-- Second boundary transition at 0 versus 1 satisfied elements:
    the suspension element alone flips Silent to Holds. -/
theorem suspension_boundary_witness :
    factsSilent.satisfiedCount = 0 ∧ factsSuspended.satisfiedCount = 1 ∧
    sgb5S5Verdict factsSilent = StatutoryVerdict.silent ∧
    sgb5S5Verdict factsSuspended = StatutoryVerdict.holds ∧
    factsSuspended.satisfiedCount = factsSilent.satisfiedCount + 1 := by
  decide

end NormVM.Clusters.SgbFiveS5Versicherungspflicht
