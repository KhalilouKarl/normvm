import NormVM.DeonticCore

-- Public verified interface for the ZPO § 57 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS57.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s57_prozesspfleger"
def statutoryCitation : String := "ZPO § 57 Abs. 1"

/-- Verdict from the three § 57 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (unrepresentedIncapablePartySued dangerInDelay applicationFiled : Bool) :
    StatutoryVerdict :=
  if unrepresentedIncapablePartySued then
    (if dangerInDelay && applicationFiled
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS57.Export
