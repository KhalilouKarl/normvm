import NormVM.DeonticCore

-- Public verified interface for the ZPO § 181 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS181.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s181_ersatzzustellung_durch_niederlegung"
def statutoryCitation : String := "ZPO § 181 Abs. 1"

/-- Verdict from the three § 181 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (deliveryNotFeasible depositPlaceLawful writtenNoticeGiven : Bool) :
    StatutoryVerdict :=
  if deliveryNotFeasible then
    (if depositPlaceLawful && writtenNoticeGiven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS181.Export
