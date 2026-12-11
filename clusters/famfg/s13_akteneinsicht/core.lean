import NormVM.DeonticCore

-- FamFG § 13 Abs. 2 (Akteneinsicht durch Personen, die nicht am Verfahren beteiligt sind): conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS13

open NormVM.DeonticCore

/-- Conditions of FamFG § 13 Abs. 2 as Boolean facts about one inspection request. -/
structure Section13Facts where
  /-- Trigger: die Person ist an dem Verfahren nicht beteiligt. -/
  nonPartyRequester : Bool
  /-- Satz 1: ein berechtigtes Interesse glaubhaft machen. -/
  legitimateInterestCredible : Bool
  /-- Satz 1: schutzwürdige Interessen eines Beteiligten oder eines Dritten entgegenstehen. -/
  protectedInterestsOpposed : Bool
  /-- Satz 2: ein Fall des § 1758 BGB liegt vor. -/
  case1758Bgb : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the requester is a party (Abs. 2 not engaged);
    Holds only when the legitimate interest is credible, no protected interests oppose,
    and no § 1758 BGB case applies; otherwise Negated. -/
def section13Verdict (f : Section13Facts) : StatutoryVerdict :=
  if f.nonPartyRequester then
    (if f.legitimateInterestCredible && !f.protectedInterestsOpposed && !f.case1758Bgb
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No non-party requester: Abs. 2 is not engaged. -/
def factsSilent : Section13Facts :=
  { nonPartyRequester := false, legitimateInterestCredible := false,
    protectedInterestsOpposed := false, case1758Bgb := false }

/-- Non-party requester with a credible legitimate interest, no opposing protected interests,
    and no § 1758 BGB case (all conditions met). -/
def factsHolds : Section13Facts :=
  { nonPartyRequester := true, legitimateInterestCredible := true,
    protectedInterestsOpposed := false, case1758Bgb := false }

/-- Same as factsHolds, but a § 1758 BGB case applies. -/
def factsExcluded : Section13Facts :=
  { nonPartyRequester := true, legitimateInterestCredible := true,
    protectedInterestsOpposed := false, case1758Bgb := true }

/-- Non-party requester with several conditions failing. -/
def factsMultiFail : Section13Facts :=
  { nonPartyRequester := true, legitimateInterestCredible := false,
    protectedInterestsOpposed := true, case1758Bgb := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section13Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section13Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section13Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the § 1758 BGB case from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section13Verdict factsHolds = StatutoryVerdict.holds ∧
    section13Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the non-party trigger, the credible legitimate interest, and the absence
    of both opposing factors. -/
theorem holds_requires_all_elements (f : Section13Facts)
    (h : section13Verdict f = StatutoryVerdict.holds) :
    f.nonPartyRequester = true ∧ f.legitimateInterestCredible = true ∧
    f.protectedInterestsOpposed = false ∧ f.case1758Bgb = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the requester is not a non-party. -/
theorem silent_requires_non_party (f : Section13Facts)
    (h : section13Verdict f = StatutoryVerdict.silent) :
    f.nonPartyRequester = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS13
