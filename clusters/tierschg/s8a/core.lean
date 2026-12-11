import NormVM.DeonticCore

-- TierSchG § 8a Abs. 1 Satz 2 (Genehmigung gilt als erteilt): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.TierschgS8a

open NormVM.DeonticCore

/-- Conditions of TierSchG § 8a Abs. 1 Satz 2 Nr. 1 to 4 as Boolean facts about one trial. -/
structure Section8aFacts where
  /-- Trigger: das Versuchsvorhaben fällt unter Abs. 1 Satz 1 (Nr. 1, 2 oder 3). -/
  simplifiedProcedureCase : Bool
  /-- Satz 2 Nr. 1: die Prüfung durch die zuständige Behörde ergibt das Vorliegen der
      genannten Voraussetzungen des § 8 Abs. 1 Satz 2. -/
  reviewRequirementsConfirmed : Bool
  /-- Satz 2 Nr. 2: die zuständige Behörde hat eine Festlegung über die rückblickende
      Bewertung getroffen. -/
  retrospectiveAssessmentFixed : Bool
  /-- Satz 2 Nr. 3: die zuständige Behörde hat nicht innerhalb der Frist abschließend
      entschieden. -/
  noDecisionWithinDeadline : Bool
  /-- Satz 2 Nr. 4: die zuständige Behörde hat dem Antragsteller das Vorliegen nach Nr. 1
      und die Festlegung nach Nr. 2 mitgeteilt. -/
  applicantNotifiedOfReview : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the case does not fall under Abs. 1 Satz 1;
    Holds only when all four conditions of Satz 2 hold; otherwise Negated. -/
def section8aVerdict (f : Section8aFacts) : StatutoryVerdict :=
  if f.simplifiedProcedureCase then
    (if f.reviewRequirementsConfirmed && f.retrospectiveAssessmentFixed
        && f.noDecisionWithinDeadline && f.applicantNotifiedOfReview
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Case outside Abs. 1 Satz 1: Abs. 1 Satz 2 is not engaged. -/
def factsSilent : Section8aFacts :=
  { simplifiedProcedureCase := false, reviewRequirementsConfirmed := false,
    retrospectiveAssessmentFixed := false, noDecisionWithinDeadline := false,
    applicantNotifiedOfReview := false }

/-- Simplified-procedure case with all four conditions of Satz 2 met. -/
def factsHolds : Section8aFacts :=
  { simplifiedProcedureCase := true, reviewRequirementsConfirmed := true,
    retrospectiveAssessmentFixed := true, noDecisionWithinDeadline := true,
    applicantNotifiedOfReview := true }

/-- Simplified-procedure case where only the review confirmation holds. -/
def factsMultiFail : Section8aFacts :=
  { simplifiedProcedureCase := true, reviewRequirementsConfirmed := true,
    retrospectiveAssessmentFixed := false, noDecisionWithinDeadline := false,
    applicantNotifiedOfReview := false }

/-- Same as factsHolds, but the applicant has not been notified (Satz 2 Nr. 4 fails). -/
def factsNotNotified : Section8aFacts :=
  { simplifiedProcedureCase := true, reviewRequirementsConfirmed := true,
    retrospectiveAssessmentFixed := true, noDecisionWithinDeadline := true,
    applicantNotifiedOfReview := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section8aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section8aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section8aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the applicant notification from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section8aVerdict factsHolds = StatutoryVerdict.holds ∧
    section8aVerdict factsNotNotified = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Satz 2 Nr. 1 to 4. -/
theorem holds_requires_all_elements (f : Section8aFacts)
    (h : section8aVerdict f = StatutoryVerdict.holds) :
    f.simplifiedProcedureCase = true ∧ f.reviewRequirementsConfirmed = true ∧
    f.retrospectiveAssessmentFixed = true ∧ f.noDecisionWithinDeadline = true ∧
    f.applicantNotifiedOfReview = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the case does not fall under Abs. 1 Satz 1. -/
theorem silent_requires_no_trigger (f : Section8aFacts)
    (h : section8aVerdict f = StatutoryVerdict.silent) :
    f.simplifiedProcedureCase = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.TierschgS8a
