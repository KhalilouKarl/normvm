import NormVM.DeonticCore

-- Public verified interface for the AktG § 137 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS137.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s137_abstimmung_ueber_wahlvorschlaege_aktionaeren"
def statutoryCitation : String := "AktG § 137"

/-- Verdict from the four § 137 elements, in the same order as core.lean. -/
def evalVerdict (proposalMade nomineeRequested minorityDemands : Bool)
    (minorityShareBps : Int) : StatutoryVerdict :=
  if proposalMade then
    (if nomineeRequested && minorityDemands && decide (1000 ≤ minorityShareBps)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true 1000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false 0 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS137.Export
