import NormVM.DeonticCore

-- ZPO § 29c Abs. 1 (Gerichtsstand fuer Klagen aus Haustuergeschaeften): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS29c

open NormVM.DeonticCore

/-- Conditions of ZPO § 29c Abs. 1 Satz 1 (with the Verbraucher definition of Abs. 2) as Boolean facts. -/
structure Section29cFacts where
  /-- Trigger: Klage aus außerhalb von Geschäftsräumen geschlossenem Vertrag (§ 312b BGB). -/
  offPremisesContractClaim : Bool
  /-- Abs. 2: Verbraucher ist eine natürliche Person, die nicht überwiegend gewerblich oder beruflich handelt. -/
  isVerbraucher : Bool
  /-- Abs. 1 Satz 1: Wohnsitz (ersatzweise gewöhnlicher Aufenthalt) zur Zeit der Klageerhebung im Bezirk des Gerichts. -/
  residenceInCourtDistrictAtFiling : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the action does not arise from an off-premises contract;
    Holds only when the consumer condition and the residence condition both hold;
    otherwise Negated. -/
def section29cVerdict (f : Section29cFacts) : StatutoryVerdict :=
  if f.offPremisesContractClaim then
    (if f.isVerbraucher && f.residenceInCourtDistrictAtFiling
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No off-premises contract claim: § 29c Abs. 1 is not engaged. -/
def factsSilent : Section29cFacts :=
  { offPremisesContractClaim := false, isVerbraucher := false,
    residenceInCourtDistrictAtFiling := false }

/-- Off-premises contract claim, consumer is a natural person, residence in the district at filing. -/
def factsHolds : Section29cFacts :=
  { offPremisesContractClaim := true, isVerbraucher := true,
    residenceInCourtDistrictAtFiling := true }

/-- Same as factsHolds, but the residence at filing is not in the district of this court. -/
def factsNoResidence : Section29cFacts :=
  { offPremisesContractClaim := true, isVerbraucher := true,
    residenceInCourtDistrictAtFiling := false }

/-- Off-premises contract claim with the consumer condition and the residence condition both failing. -/
def factsMultiFail : Section29cFacts :=
  { offPremisesContractClaim := true, isVerbraucher := false,
    residenceInCourtDistrictAtFiling := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section29cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section29cVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section29cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the residence condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section29cVerdict factsHolds = StatutoryVerdict.holds ∧
    section29cVerdict factsNoResidence = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the consumer condition and the residence condition. -/
theorem holds_requires_all_elements (f : Section29cFacts)
    (h : section29cVerdict f = StatutoryVerdict.holds) :
    f.offPremisesContractClaim = true ∧ f.isVerbraucher = true ∧
    f.residenceInCourtDistrictAtFiling = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section29cFacts)
    (h : section29cVerdict f = StatutoryVerdict.silent) :
    f.offPremisesContractClaim = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS29c
