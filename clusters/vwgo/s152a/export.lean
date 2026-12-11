import NormVM.DeonticCore

-- Public verified interface for the VwGO § 152a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS152a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s152a"
def statutoryCitation : String := "VwGO § 152a Abs. 1"

/-- Verdict from the four § 152a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (objectionRaised decisionIsFinal noRemedyAvailable hearingViolatedRelevantly : Bool) :
    StatutoryVerdict :=
  if objectionRaised then
    (if decisionIsFinal && noRemedyAvailable && hearingViolatedRelevantly
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS152a.Export
