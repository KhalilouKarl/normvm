import NormVM.DeonticCore

-- Public verified interface for the ZPO § 887 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS887.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s887_vertretbare_handlungen"
def statutoryCitation : String := "ZPO § 887 Abs. 1"

/-- Verdict from the three § 887 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (obligationToActNotFulfilled actPerformableByThird authorizationAppliedFor : Bool) :
    StatutoryVerdict :=
  if obligationToActNotFulfilled then
    (if actPerformableByThird && authorizationAppliedFor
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

end NormVM.Clusters.ZpoS887.Export
