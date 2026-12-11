import NormVM.DeonticCore

-- HGB § 89b Abs. 1 (Ausgleichsanspruch des Handelsvertreters): formal model of the
-- four conditions of paragraph 1. Other paragraphs are out of scope.
-- Research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.HgbS89b

open NormVM.DeonticCore

/-- The four conditions of § 89b Abs. 1 as Boolean facts about one contract. -/
structure Section89bFacts where
  /-- contract_ended: nach Beendigung des Vertragsverhältnisses (Satz 1). -/
  contractEnded : Bool
  /-- customer_won_by_agent: neue Kunden, die der Handelsvertreter geworben hat (Satz 1, Nr. 1; Gleichstellung Satz 2). -/
  customerWonByAgent : Bool
  /-- principal_benefit: erhebliche Vorteile des Unternehmers (Nr. 1). -/
  principalBenefit : Bool
  /-- payment_equitable: Zahlung eines Ausgleichs entspricht der Billigkeit (Nr. 2). -/
  paymentEquitable : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the contract has not ended; Holds only when all
    four conditions hold; otherwise Negated. -/
def section89bVerdict (f : Section89bFacts) : StatutoryVerdict :=
  if f.contractEnded then
    (if f.customerWonByAgent && f.principalBenefit && f.paymentEquitable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Contract not ended: § 89b Abs. 1 is not engaged. -/
def factsSilent : Section89bFacts :=
  { contractEnded := false, customerWonByAgent := false,
    principalBenefit := false, paymentEquitable := false }

/-- Contract ended, but the Nr. 1 benefit condition fails. -/
def factsNegated : Section89bFacts :=
  { contractEnded := true, customerWonByAgent := true,
    principalBenefit := false, paymentEquitable := true }

/-- Contract ended and all four conditions hold. -/
def factsHolds : Section89bFacts :=
  { contractEnded := true, customerWonByAgent := true,
    principalBenefit := true, paymentEquitable := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section89bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section89bVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section89bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ in exactly one element (principal_benefit),
    and the verdicts differ (Negated versus Holds). -/
theorem boundary_witness :
    factsHolds.contractEnded = factsNegated.contractEnded ∧
    factsHolds.customerWonByAgent = factsNegated.customerWonByAgent ∧
    factsHolds.paymentEquitable = factsNegated.paymentEquitable ∧
    factsHolds.principalBenefit ≠ factsNegated.principalBenefit ∧
    section89bVerdict factsNegated = StatutoryVerdict.negated ∧
    section89bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces every condition of § 89b Abs. 1. -/
theorem holds_requires_all_elements (f : Section89bFacts)
    (h : section89bVerdict f = StatutoryVerdict.holds) :
    f.contractEnded = true ∧ f.customerWonByAgent = true ∧
    f.principalBenefit = true ∧ f.paymentEquitable = true := by
  cases f with
  | mk c w p e =>
    cases c <;> cases w <;> cases p <;> cases e <;> revert h <;> decide

end NormVM.Clusters.HgbS89b
