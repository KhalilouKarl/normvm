import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 87 Abs. 1 Nr. 6 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS87.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s87_mitbestimmungsrechte"
def statutoryCitation : String := "BetrVG § 87 Abs. 1 Nr. 6"

/-- Verdict from the four conditions, in the same order as core.lean. -/
def evalVerdict (technicalDevice designedToMonitor introducedOrApplied noStatuteOrCollectiveRule : Bool) :
    StatutoryVerdict :=
  if technicalDevice then
    (if designedToMonitor && introducedOrApplied && noStatuteOrCollectiveRule
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS87.Export
