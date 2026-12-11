import NormVM.DeonticCore

-- AktG § 136 Abs. 1 Satz 1 (Ausschluß des Stimmrechts): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS136

open NormVM.DeonticCore

/-- Conditions of AktG § 136 Abs. 1 Satz 1 as Boolean facts about one resolution. -/
structure Section136Facts where
  /-- Trigger: über die Angelegenheit wird Beschluß gefaßt. -/
  resolutionBeingTaken : Bool
  /-- Der Beschluß betrifft, ob die Person zu entlasten oder von einer Verbindlichkeit
      zu befreien ist oder ob die Gesellschaft gegen sie einen Anspruch geltend machen soll. -/
  resolutionConcernsDischargeReleaseOrClaim : Bool
  /-- Die Person übt das Stimmrecht für sich oder für einen anderen aus. -/
  votesForSelfOrOther : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no resolution is taken; Holds only when the resolution
    concerns the person's discharge, release or a company claim and the person votes for
    themselves or another; otherwise Negated. -/
def section136Verdict (f : Section136Facts) : StatutoryVerdict :=
  if f.resolutionBeingTaken then
    (if f.resolutionConcernsDischargeReleaseOrClaim && f.votesForSelfOrOther
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No resolution is taken: § 136 Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section136Facts :=
  { resolutionBeingTaken := false, resolutionConcernsDischargeReleaseOrClaim := false,
    votesForSelfOrOther := false }

/-- A resolution on discharge, release or a company claim, and the person votes for
    themselves or another (all conditions met). -/
def factsHolds : Section136Facts :=
  { resolutionBeingTaken := true, resolutionConcernsDischargeReleaseOrClaim := true,
    votesForSelfOrOther := true }

/-- Same resolution, but the subject matter does not concern the person's discharge,
    release or a company claim. -/
def factsNotSubject : Section136Facts :=
  { resolutionBeingTaken := true, resolutionConcernsDischargeReleaseOrClaim := false,
    votesForSelfOrOther := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section136Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the resolution is taken but the subject matter is not covered
    and the person does not vote in the excluded way. -/
theorem negated_witness :
    section136Verdict
      { resolutionBeingTaken := true, resolutionConcernsDischargeReleaseOrClaim := false,
        votesForSelfOrOther := false } = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section136Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the subject-matter condition from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section136Verdict factsHolds = StatutoryVerdict.holds ∧
    section136Verdict factsNotSubject = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section136Facts)
    (h : section136Verdict f = StatutoryVerdict.holds) :
    f.resolutionBeingTaken = true ∧ f.resolutionConcernsDischargeReleaseOrClaim = true ∧
    f.votesForSelfOrOther = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS136
