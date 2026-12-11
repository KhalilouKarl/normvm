import NormVM.DeonticCore

-- ZPO § 93b Abs. 1 Satz 1 (Kosten bei Räumungsklagen über Wohnraum): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS93b

open NormVM.DeonticCore

/-- Conditions of ZPO § 93b Abs. 1 Satz 1 as Boolean facts about one eviction claim. -/
structure Section93bFacts where
  /-- Trigger: eine Klage auf Räumung von Wohnraum wird stattgegeben. -/
  evictionClaimGranted : Bool
  /-- Stattgabe mit Rücksicht darauf, dass das Fortsetzungsverlangen des Beklagten
      wegen der berechtigten Interessen des Klägers nicht gerechtfertigt ist. -/
  continuationUnjustified : Bool
  /-- Der Beklagte hatte die Fortsetzung des Mietverhältnisses unter Angabe von Gründen verlangt. -/
  tenantDemandedWithReasons : Bool
  /-- Der Kläger obsiegt aus Gründen, die erst nachträglich entstanden sind. -/
  groundsArisenOnlyLater : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the eviction claim is not granted;
    Holds only when every condition of Satz 1 holds; otherwise Negated. -/
def section93bVerdict (f : Section93bFacts) : StatutoryVerdict :=
  if f.evictionClaimGranted then
    (if f.continuationUnjustified && f.tenantDemandedWithReasons && f.groundsArisenOnlyLater
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No granted eviction claim: § 93b Abs. 1 is not engaged. -/
def factsSilent : Section93bFacts :=
  { evictionClaimGranted := false, continuationUnjustified := false,
    tenantDemandedWithReasons := false, groundsArisenOnlyLater := false }

/-- Granted eviction claim with all conditions of Satz 1 met. -/
def factsHolds : Section93bFacts :=
  { evictionClaimGranted := true, continuationUnjustified := true,
    tenantDemandedWithReasons := true, groundsArisenOnlyLater := true }

/-- Same as factsHolds, but the tenant never demanded continuation with reasons. -/
def factsNoReasons : Section93bFacts :=
  { evictionClaimGranted := true, continuationUnjustified := true,
    tenantDemandedWithReasons := false, groundsArisenOnlyLater := true }

/-- Granted eviction claim with several conditions failing. -/
def factsMultiFail : Section93bFacts :=
  { evictionClaimGranted := true, continuationUnjustified := false,
    tenantDemandedWithReasons := false, groundsArisenOnlyLater := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section93bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section93bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section93bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the tenant's reasoned demand from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section93bVerdict factsHolds = StatutoryVerdict.holds ∧
    section93bVerdict factsNoReasons = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and the granted eviction claim. -/
theorem holds_requires_all_elements (f : Section93bFacts)
    (h : section93bVerdict f = StatutoryVerdict.holds) :
    f.evictionClaimGranted = true ∧ f.continuationUnjustified = true ∧
    f.tenantDemandedWithReasons = true ∧ f.groundsArisenOnlyLater = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the eviction claim is not granted. -/
theorem silent_requires_no_grant (f : Section93bFacts)
    (h : section93bVerdict f = StatutoryVerdict.silent) :
    f.evictionClaimGranted = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS93b
