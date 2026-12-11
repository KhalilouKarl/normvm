import NormVM.DeonticCore

-- ArbGG § 98 Abs. 1: Einleitung des Verfahrens auf Antrag (Abs. 1 only; Abs. 2 to 6 out of scope).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS98

open NormVM.DeonticCore

/-- The four conditions of ArbGG § 98 Abs. 1 as Boolean facts about one application. -/
structure Section98Facts where
  /-- E1: Fall des § 2a Absatz 1 Nummer 5 (trigger). -/
  inScope2a1Nr5 : Bool
  /-- E2: Antragsteller ist jede natürliche oder juristische Person oder eine Gewerkschaft
      oder eine Vereinigung von Arbeitgebern. -/
  applicantEligible : Bool
  /-- E3: geltend macht, in Rechten verletzt zu sein oder in absehbarer Zeit verletzt zu werden. -/
  claimsRightsViolatedOrImminent : Bool
  /-- E4: Geltendmachung nach Bekanntmachung der Allgemeinverbindlicherklärung oder der Rechtsverordnung. -/
  claimAfterPublication : Bool
  deriving DecidableEq, Repr

/-- Number of the four elements that hold (0 to 4). -/
def Section98Facts.satisfiedCount (f : Section98Facts) : Nat :=
  cond f.inScope2a1Nr5 1 0 + cond f.applicantEligible 1 0
    + cond f.claimsRightsViolatedOrImminent 1 0 + cond f.claimAfterPublication 1 0

/-- Three-valued verdict. Silent when the case is outside § 2a Absatz 1 Nummer 5;
    Holds only when all four elements hold; otherwise Negated. -/
def section98Verdict (f : Section98Facts) : StatutoryVerdict :=
  if f.inScope2a1Nr5 then
    (if f.applicantEligible && f.claimsRightsViolatedOrImminent && f.claimAfterPublication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Outside § 2a Absatz 1 Nummer 5: § 98 Abs. 1 is not engaged. -/
def factsSilent : Section98Facts :=
  { inScope2a1Nr5 := false, applicantEligible := false,
    claimsRightsViolatedOrImminent := false, claimAfterPublication := false }

/-- In scope, but the applicant is neither a person, a union nor an employers' association (3 of 4). -/
def factsNotEligible : Section98Facts :=
  { inScope2a1Nr5 := true, applicantEligible := false,
    claimsRightsViolatedOrImminent := true, claimAfterPublication := true }

/-- In scope, eligible applicant, claim made after publication (4 of 4). -/
def factsApplication : Section98Facts :=
  { inScope2a1Nr5 := true, applicantEligible := true,
    claimsRightsViolatedOrImminent := true, claimAfterPublication := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section98Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an ineligible applicant in scope. -/
theorem negated_witness : section98Verdict factsNotEligible = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions of Abs. 1 met. -/
theorem holds_witness : section98Verdict factsApplication = StatutoryVerdict.holds := by
  decide

/-- Boundary at 3 versus 4 satisfied elements: restoring applicant eligibility flips Negated to Holds. -/
theorem boundary_witness :
    factsNotEligible.satisfiedCount = 3 ∧ factsApplication.satisfiedCount = 4 ∧
    section98Verdict factsNotEligible = StatutoryVerdict.negated ∧
    section98Verdict factsApplication = StatutoryVerdict.holds ∧
    factsApplication.satisfiedCount = factsNotEligible.satisfiedCount + 1 := by
  decide

/-- Holds forces every element of Abs. 1. -/
theorem holds_requires_all_elements (f : Section98Facts)
    (h : section98Verdict f = StatutoryVerdict.holds) :
    f.inScope2a1Nr5 = true ∧ f.applicantEligible = true ∧
    f.claimsRightsViolatedOrImminent = true ∧ f.claimAfterPublication = true := by
  cases f with
  | mk s a c p => cases s <;> cases a <;> cases c <;> cases p <;> revert h <;> decide

/-- Silent is reached only when the trigger element is absent. -/
theorem silent_requires_no_trigger (f : Section98Facts)
    (h : section98Verdict f = StatutoryVerdict.silent) :
    f.inScope2a1Nr5 = false := by
  cases f with
  | mk s a c p => cases s <;> cases a <;> cases c <;> cases p <;> revert h <;> decide

end NormVM.Clusters.ArbggS98
