import NormVM.DeonticCore

-- Public verified interface for the ZVG § 50 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZvgS50.Export

open NormVM.DeonticCore

def clusterId : String := "zvg_s50"
def statutoryCitation : String := "ZVG § 50 Abs. 2"

/-- Verdict from the three § 50 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (consideredInMinimumBid conditionalRightConditionFails
    gesamthypothekExtinction : Bool) : StatutoryVerdict :=
  if consideredInMinimumBid then
    (if conditionalRightConditionFails || gesamthypothekExtinction
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZvgS50.Export
