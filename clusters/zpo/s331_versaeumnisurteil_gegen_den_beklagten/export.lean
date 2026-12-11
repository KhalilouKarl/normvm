import NormVM.DeonticCore

-- Public verified interface for the ZPO § 331 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS331.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s331_versaeumnisurteil_gegen_den_beklagten"
def statutoryCitation : String := "ZPO § 331 Abs. 1 Satz 1"

/-- Verdict from the three § 331 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (applicationForDefaultJudgment defendantAbsentFromHearing
    excludedSubmissionTopic : Bool) : StatutoryVerdict :=
  if applicationForDefaultJudgment then
    (if defendantAbsentFromHearing && !excludedSubmissionTopic
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS331.Export
