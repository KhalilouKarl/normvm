import NormVM.DeonticCore

-- BGB § 312g Abs. 1 (Widerrufsrecht bei außerhalb von Geschäftsräumen geschlossenen Verträgen
-- und bei Fernabsatzverträgen). Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.BgbS312gWiderrufsrecht

open NormVM.DeonticCore

/-- Inputs for one contract under the § 312g Abs. 1 rule. -/
structure Section312gFacts where
  /-- Verbraucher, on whose side the withdrawal right would arise. -/
  consumerParty : Bool
  /-- Vertrag außerhalb von Geschäftsräumen geschlossen. -/
  outsideBusinessPremises : Bool
  /-- Fernabsatzvertrag. -/
  distanceContract : Bool
  deriving DecidableEq, Repr

/-- Number of the three § 312g Abs. 1 inputs that hold (0 to 3). -/
def Section312gFacts.satisfiedCount (f : Section312gFacts) : Nat :=
  cond f.consumerParty 1 0 + cond f.outsideBusinessPremises 1 0 + cond f.distanceContract 1 0

/-- Three-valued § 312g Abs. 1 verdict. Silent when the contract is neither concluded
    outside business premises nor a distance contract (the norm is not engaged).
    Holds when the contract type is met and the consumer is the Verbraucher;
    Negated when the contract type is met but the party is not the Verbraucher. -/
def widerrufsrechtVerdict (f : Section312gFacts) : StatutoryVerdict :=
  if f.outsideBusinessPremises || f.distanceContract then
    (if f.consumerParty then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- A purchase in a shop: neither contract type is named, so § 312g Abs. 1 is not engaged. -/
def factsSilent : Section312gFacts :=
  { consumerParty := true, outsideBusinessPremises := false, distanceContract := false }

/-- An off-premises contract concluded with a party who is not a Verbraucher (1 of 3 inputs). -/
def factsNoConsumer : Section312gFacts :=
  { consumerParty := false, outsideBusinessPremises := true, distanceContract := false }

/-- An off-premises contract concluded with a Verbraucher (2 of 3 inputs). -/
def factsOutside : Section312gFacts :=
  { consumerParty := true, outsideBusinessPremises := true, distanceContract := false }

/-- A distance contract concluded with a Verbraucher. -/
def factsDistance : Section312gFacts :=
  { consumerParty := true, outsideBusinessPremises := false, distanceContract := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : widerrufsrechtVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an off-premises contract with a party who is not a Verbraucher. -/
theorem negated_witness : widerrufsrechtVerdict factsNoConsumer = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an off-premises contract with a Verbraucher. -/
theorem holds_witness : widerrufsrechtVerdict factsOutside = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 1 versus 2 satisfied inputs: adding the Verbraucher
    element flips Negated to Holds with the contract type fixed. -/
theorem boundary_witness :
    factsNoConsumer.satisfiedCount = 1 ∧ factsOutside.satisfiedCount = 2 ∧
    widerrufsrechtVerdict factsNoConsumer = StatutoryVerdict.negated ∧
    widerrufsrechtVerdict factsOutside = StatutoryVerdict.holds ∧
    factsOutside.satisfiedCount = factsNoConsumer.satisfiedCount + 1 := by
  decide

/-- Holds forces the Verbraucher element. -/
theorem holds_requires_consumer (f : Section312gFacts)
    (h : widerrufsrechtVerdict f = StatutoryVerdict.holds) :
    f.consumerParty = true := by
  cases f with
  | mk c o d =>
    cases c <;> cases o <;> cases d <;> revert h <;> decide

/-- Silent is reached only when neither contract type is present. -/
theorem silent_requires_no_contract_type (f : Section312gFacts)
    (h : widerrufsrechtVerdict f = StatutoryVerdict.silent) :
    f.outsideBusinessPremises = false ∧ f.distanceContract = false := by
  cases f with
  | mk c o d =>
    cases c <;> cases o <;> cases d <;> revert h <;> decide

end NormVM.Clusters.BgbS312gWiderrufsrecht
