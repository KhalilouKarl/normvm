import NormVM.DeonticCore

-- Public verified interface for the AktG § 136 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS136.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s136_ausschluss_stimmrechts"
def statutoryCitation : String := "AktG § 136 Abs. 1 Satz 1"

/-- Verdict from the three § 136 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (resolutionBeingTaken resolutionConcernsDischargeReleaseOrClaim
    votesForSelfOrOther : Bool) : StatutoryVerdict :=
  if resolutionBeingTaken then
    (if resolutionConcernsDischargeReleaseOrClaim && votesForSelfOrOther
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

end NormVM.Clusters.AktgS136.Export
