import NormVM.DeonticCore

-- Public verified interface for the ZPO § 566 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS566.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s566_sprungrevision"
def statutoryCitation : String := "ZPO § 566 Abs. 1 Satz 1"

/-- Verdict from the four § 566 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (firstInstanceJudgmentWithoutLeave applicationFiled opponentConsents
    revisionCourtAdmits : Bool) : StatutoryVerdict :=
  if firstInstanceJudgmentWithoutLeave then
    (if applicationFiled && opponentConsents && revisionCourtAdmits
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS566.Export
