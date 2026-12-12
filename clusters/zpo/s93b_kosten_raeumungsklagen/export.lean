import NormVM.DeonticCore

-- Public verified interface for the ZPO § 93b Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS93b.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s93b_kosten_raeumungsklagen"
def statutoryCitation : String := "ZPO § 93b Abs. 1 Satz 1"

/-- Verdict from the four § 93b Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (evictionClaimGranted continuationUnjustified tenantDemandedWithReasons
    groundsArisenOnlyLater : Bool) : StatutoryVerdict :=
  if evictionClaimGranted then
    (if continuationUnjustified && tenantDemandedWithReasons && groundsArisenOnlyLater
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS93b.Export
