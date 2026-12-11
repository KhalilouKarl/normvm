import NormVM.DeonticCore

-- Public verified interface for the VwGO § 158 cluster (Abs. 1 and Abs. 2).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS158.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s158"
def statutoryCitation : String := "VwGO § 158"

/-- Verdict from the three § 158 elements, in the same order as core.lean. -/
def evalVerdict (costChallenged mainDecisionIssued mainAppealFiled : Bool) : StatutoryVerdict :=
  if costChallenged then
    (if !(mainDecisionIssued && mainAppealFiled)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS158.Export
