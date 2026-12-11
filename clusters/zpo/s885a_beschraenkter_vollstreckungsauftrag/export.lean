import NormVM.DeonticCore

-- Public verified interface for the ZPO § 885a Abs. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS885a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s885a_beschraenkter_vollstreckungsauftrag"
def statutoryCitation : String := "ZPO § 885a Abs. 5"

/-- Verdict from the three § 885a Abs. 5 elements, in the same order as core.lean. -/
def evalVerdict (debtorDemandsSurrender unseizableGoods noExpectedProceeds : Bool) : StatutoryVerdict :=
  if debtorDemandsSurrender then
    (if unseizableGoods || noExpectedProceeds then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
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

end NormVM.Clusters.ZpoS885a.Export
