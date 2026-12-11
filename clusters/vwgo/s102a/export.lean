import NormVM.DeonticCore

-- Public verified interface for the VwGO § 102a Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS102a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s102a"
def statutoryCitation : String := "VwGO § 102a Abs. 2 Satz 1"

/-- Verdict from the four § 102a elements, in the same order as core.lean. -/
def evalVerdict (videoParticipationConsidered suitableCase capacityAvailable
    initiatedByApplicationOrExOfficio : Bool) : StatutoryVerdict :=
  if videoParticipationConsidered then
    (if suitableCase && capacityAvailable && initiatedByApplicationOrExOfficio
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

end NormVM.Clusters.VwgoS102a.Export
