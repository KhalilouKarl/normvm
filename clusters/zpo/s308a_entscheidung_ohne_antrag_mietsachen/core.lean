import NormVM.DeonticCore

-- ZPO § 308a Abs. 1 (Entscheidung ohne Antrag in Mietsachen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS308a

open NormVM.DeonticCore

/-- Conditions of ZPO § 308a Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section308aFacts where
  /-- Trigger: Streitigkeit zwischen Vermieter und Mieter oder Mieter und Untermieter wegen Räumung von Wohnraum. -/
  evictionDisputeResidential : Bool
  /-- Das Gericht erachtet den Räumungsanspruch für unbegründet. -/
  evictionClaimUnfounded : Bool
  /-- Der Mieter kann nach §§ 574 bis 574b BGB eine Fortsetzung des Mietverhältnisses verlangen. -/
  tenantContinuationClaim : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the dispute is not an eviction dispute over residential
    premises between the named parties; Holds only when the eviction claim is considered unfounded
    and the tenant can demand continuation; otherwise Negated. -/
def section308aVerdict (f : Section308aFacts) : StatutoryVerdict :=
  if f.evictionDisputeResidential then
    (if f.evictionClaimUnfounded && f.tenantContinuationClaim
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not an eviction dispute over residential premises: § 308a Abs. 1 is not engaged. -/
def factsSilent : Section308aFacts :=
  { evictionDisputeResidential := false, evictionClaimUnfounded := false,
    tenantContinuationClaim := false }

/-- Eviction dispute over residential premises; claim considered unfounded because the tenant
    can demand continuation (all conditions met). -/
def factsHolds : Section308aFacts :=
  { evictionDisputeResidential := true, evictionClaimUnfounded := true,
    tenantContinuationClaim := true }

/-- Same as factsHolds, but the tenant cannot demand continuation. -/
def factsNoContinuation : Section308aFacts :=
  { evictionDisputeResidential := true, evictionClaimUnfounded := true,
    tenantContinuationClaim := false }

/-- Eviction dispute where the eviction claim is not considered unfounded and no continuation
    right exists. -/
def factsMultiFail : Section308aFacts :=
  { evictionDisputeResidential := true, evictionClaimUnfounded := false,
    tenantContinuationClaim := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section308aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section308aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section308aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the continuation claim from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section308aVerdict factsHolds = StatutoryVerdict.holds ∧
    section308aVerdict factsNoContinuation = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section308aFacts)
    (h : section308aVerdict f = StatutoryVerdict.holds) :
    f.evictionDisputeResidential = true ∧ f.evictionClaimUnfounded = true ∧
    f.tenantContinuationClaim = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section308aFacts)
    (h : section308aVerdict f = StatutoryVerdict.silent) :
    f.evictionDisputeResidential = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS308a
