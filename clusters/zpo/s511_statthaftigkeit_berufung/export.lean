import NormVM.DeonticCore

-- Public verified interface for the ZPO § 511 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS511.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s511_statthaftigkeit_berufung"
def statutoryCitation : String := "ZPO § 511 Abs. 2"

/-- Verdict from the three § 511 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (appealAgainstFirstInstanceJudgment : Bool) (appealValueCents : Int)
    (allowedByFirstInstance : Bool) : StatutoryVerdict :=
  if appealAgainstFirstInstanceJudgment then
    (if decide (100000 < appealValueCents) || allowedByFirstInstance
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 100001 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 0 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS511.Export
