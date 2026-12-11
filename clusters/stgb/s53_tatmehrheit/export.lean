import NormVM.DeonticCore

-- Public verified interface for the StGB § 53 Abs. 1 Tatmehrheit cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS53.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s53_tatmehrheit"
def statutoryCitation : String := "StGB § 53 Abs. 1"

/-- Verdict from the three § 53 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (mehrereStraftaten gleichzeitigAbgeurteilt mehrfachVerwirkt : Bool) :
    StatutoryVerdict :=
  if mehrereStraftaten then
    (if gleichzeitigAbgeurteilt && mehrfachVerwirkt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS53.Export
