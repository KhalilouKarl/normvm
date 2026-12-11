import NormVM.DeonticCore

-- Public verified interface for the AktG § 186 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS186.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s186_bezugsrecht"
def statutoryCitation : String := "AktG § 186 Abs. 3"

/-- Verdict from the three § 186 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (exclusionResolved inCapitalIncreaseResolution : Bool) (majorityShareBps : Int) :
    StatutoryVerdict :=
  if exclusionResolved then
    (if inCapitalIncreaseResolution && decide (7500 ≤ majorityShareBps)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 7500 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 5000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS186.Export
