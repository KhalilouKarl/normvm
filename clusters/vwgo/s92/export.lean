import NormVM.DeonticCore

-- Public verified interface for the VwGO § 92 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS92.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s92"
def statutoryCitation : String := "VwGO § 92 Abs. 2"

/-- Verdict from the three § 92 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (courtRequestIssued proceedingsNotPursued longerThanTwoMonths : Bool) :
    StatutoryVerdict :=
  if courtRequestIssued then
    (if proceedingsNotPursued && longerThanTwoMonths
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS92.Export
