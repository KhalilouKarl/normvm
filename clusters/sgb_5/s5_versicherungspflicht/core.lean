import NormVM.DeonticCore

-- SGB 5 § 5 Abs. 1 Nr. 1 und Nr. 2 (Versicherungspflicht): scope test for the visible categories.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SgbFiveS5Versicherungspflicht

open NormVM.DeonticCore

/-- The three visible elements of SGB 5 § 5 Abs. 1 Nr. 1 and Nr. 2 as Boolean facts about one person. -/
structure Sgb5S5Facts where
  /-- E1: Arbeiter, Angestellte und zu ihrer Berufsausbildung Beschäftigte (Nr. 1). -/
  employedWorker : Bool
  /-- E2: gegen Arbeitsentgelt beschäftigt (Nr. 1). -/
  paidForRemuneration : Bool
  /-- E3: Arbeitslosengeld nach dem Dritten Buch beziehen (Nr. 2). -/
  unemploymentBenefitReceipt : Bool
  deriving DecidableEq, Repr

/-- Number of the three visible elements that hold (0 to 3). -/
def Sgb5S5Facts.satisfiedCount (f : Sgb5S5Facts) : Nat :=
  cond f.employedWorker 1 0 + cond f.paidForRemuneration 1 0 + cond f.unemploymentBenefitReceipt 1 0

/-- Three-valued verdict. Holds when E3 holds, or when E1 and E2 both hold.
    Negated when E1 holds but E2 and E3 fail. Silent when E1 and E3 both fail. -/
def sgb5S5Verdict (f : Sgb5S5Facts) : StatutoryVerdict :=
  if f.unemploymentBenefitReceipt then
    StatutoryVerdict.holds
  else if f.employedWorker then
    (if f.paidForRemuneration then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

/-- No visible category engaged: the list does not place the person in scope. -/
def factsSilent : Sgb5S5Facts :=
  { employedWorker := false, paidForRemuneration := false, unemploymentBenefitReceipt := false }

/-- Employed worker, but not against Arbeitsentgelt and no Arbeitslosengeld receipt (1 of 3). -/
def factsNegated : Sgb5S5Facts :=
  { employedWorker := true, paidForRemuneration := false, unemploymentBenefitReceipt := false }

/-- Employed worker against Arbeitsentgelt (2 of 3). -/
def factsHolds : Sgb5S5Facts :=
  { employedWorker := true, paidForRemuneration := true, unemploymentBenefitReceipt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : sgb5S5Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: employed, but not against Arbeitsentgelt. -/
theorem negated_witness : sgb5S5Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: employed worker against Arbeitsentgelt. -/
theorem holds_witness : sgb5S5Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 1 versus 2 satisfied elements:
    adding the remuneration element flips Negated to Holds. -/
theorem boundary_witness :
    factsNegated.satisfiedCount = 1 ∧ factsHolds.satisfiedCount = 2 ∧
    sgb5S5Verdict factsNegated = StatutoryVerdict.negated ∧
    sgb5S5Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.satisfiedCount = factsNegated.satisfiedCount + 1 := by
  decide

end NormVM.Clusters.SgbFiveS5Versicherungspflicht
