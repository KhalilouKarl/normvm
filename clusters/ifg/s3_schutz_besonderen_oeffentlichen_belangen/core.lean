import NormVM.DeonticCore

-- IFG § 3 Nr. 1 (Schutz von besonderen öffentlichen Belangen): exclusion test for
-- nachteilige Auswirkungen on the listed interests a) to g).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfgS3

open NormVM.DeonticCore

/-- The three conditions of the modelled rule (IFG § 3 Nr. 1) as Boolean facts. -/
structure Section3Facts where
  /-- The subject is the claim on access to information (§ 3 Einleitung). -/
  accessClaimOnInformation : Bool
  /-- Disclosure may have adverse effects (§ 3 Nr. 1, lead-in). -/
  disclosureMayHaveAdverseEffects : Bool
  /-- The adverse effects concern an interest listed in § 3 Nr. 1 lit. a to g. -/
  affectedInterestListed : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 3 Nr. 1 verdict. Silent when no access claim is concerned;
    Holds only when all three conditions hold; otherwise Negated. -/
def section3Verdict (f : Section3Facts) : StatutoryVerdict :=
  if f.accessClaimOnInformation then
    (if f.disclosureMayHaveAdverseEffects && f.affectedInterestListed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No access claim concerned: the rule is not engaged. -/
def factsSilent : Section3Facts :=
  { accessClaimOnInformation := false, disclosureMayHaveAdverseEffects := false,
    affectedInterestListed := false }

/-- Access claim concerned, but no adverse effect on a listed interest. -/
def factsNoGround : Section3Facts :=
  { accessClaimOnInformation := true, disclosureMayHaveAdverseEffects := false,
    affectedInterestListed := false }

/-- Access claim concerned, adverse effects possible on a listed interest (all three). -/
def factsGround : Section3Facts :=
  { accessClaimOnInformation := true, disclosureMayHaveAdverseEffects := true,
    affectedInterestListed := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section3Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the claim is concerned but the ground is not met. -/
theorem negated_witness : section3Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions hold. -/
theorem holds_witness : section3Verdict factsGround = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the listed-interest element from Holds yields Negated. -/
theorem boundary_witness :
    section3Verdict { factsGround with affectedInterestListed := false } = StatutoryVerdict.negated ∧
    section3Verdict factsGround = StatutoryVerdict.holds := by
  decide

/-- Holds forces every § 3 Nr. 1 condition. -/
theorem holds_requires_all_elements (f : Section3Facts)
    (h : section3Verdict f = StatutoryVerdict.holds) :
    f.accessClaimOnInformation = true ∧ f.disclosureMayHaveAdverseEffects = true ∧
    f.affectedInterestListed = true := by
  cases f with
  | mk a d l =>
    cases a <;> cases d <;> cases l <;> revert h <;> decide

/-- Silent is reached only when no access claim is concerned. -/
theorem silent_requires_no_claim (f : Section3Facts)
    (h : section3Verdict f = StatutoryVerdict.silent) :
    f.accessClaimOnInformation = false := by
  cases f with
  | mk a d l =>
    cases a <;> cases d <;> cases l <;> revert h <;> decide

end NormVM.Clusters.IfgS3
