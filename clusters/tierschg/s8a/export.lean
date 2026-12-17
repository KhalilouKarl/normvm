import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 8a Abs. 1 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS8a.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s8a"
def statutoryCitation : String := "TierSchG § 8a Abs. 1 Satz 2"

/-- Verdict from the five § 8a elements, in the same order as core.lean. -/
def evalVerdict (simplifiedProcedureCase reviewRequirementsConfirmed retrospectiveAssessmentFixed
    noDecisionWithinDeadline applicantNotifiedOfReview : Bool) : StatutoryVerdict :=
  if simplifiedProcedureCase then
    (if reviewRequirementsConfirmed && retrospectiveAssessmentFixed
        && noDecisionWithinDeadline && applicantNotifiedOfReview
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TierschgS8a.Export
