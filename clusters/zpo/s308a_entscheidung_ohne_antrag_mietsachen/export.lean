import NormVM.DeonticCore

-- Public verified interface for the ZPO § 308a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS308a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s308a_entscheidung_ohne_antrag_mietsachen"
def statutoryCitation : String := "ZPO § 308a Abs. 1"

/-- Verdict from the three § 308a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (evictionDisputeResidential evictionClaimUnfounded tenantContinuationClaim : Bool) :
    StatutoryVerdict :=
  if evictionDisputeResidential then
    (if evictionClaimUnfounded && tenantContinuationClaim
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

end NormVM.Clusters.ZpoS308a.Export
