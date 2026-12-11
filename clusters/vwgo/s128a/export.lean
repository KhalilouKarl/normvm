import NormVM.DeonticCore

-- Public verified interface for the VwGO § 128a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS128a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s128a"
def statutoryCitation : String := "VwGO § 128a Abs. 1"

/-- Verdict from the five § 128a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (lateNewSubmission noDelayByAdmission delayExcused
    notInstructedOnConsequences littleEffortEstablishment : Bool) : StatutoryVerdict :=
  if lateNewSubmission then
    (if noDelayByAdmission || delayExcused || notInstructedOnConsequences
        || littleEffortEstablishment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS128a.Export
