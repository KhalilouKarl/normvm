import NormVM.DeonticCore

-- Public verified interface for the AktG § 120 Abs. 1 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS120.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s120_entlastung"
def statutoryCitation : String := "AktG § 120 Abs. 1 Satz 2"

/-- Verdict from the three § 120 Abs. 1 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (singleMemberDischarge hvOrdersSeparateVote minorityDemandsSeparateVote : Bool) :
    StatutoryVerdict :=
  if singleMemberDischarge then
    (if hvOrdersSeparateVote || minorityDemandsSeparateVote
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_minority_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS120.Export
