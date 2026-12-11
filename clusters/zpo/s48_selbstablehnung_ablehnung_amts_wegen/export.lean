import NormVM.DeonticCore

-- Public verified interface for the ZPO § 48 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS48.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s48_selbstablehnung_ablehnung_amts_wegen"
def statutoryCitation : String := "ZPO § 48"

/-- Verdict from the three § 48 elements, in the same order as core.lean. -/
def evalVerdict (noRequestFiled reportsRelationship doubtsArise : Bool) : StatutoryVerdict :=
  if noRequestFiled then
    (if reportsRelationship || doubtsArise then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS48.Export
