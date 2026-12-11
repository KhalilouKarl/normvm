import NormVM.DeonticCore

-- Public verified interface for the ZVG § 44 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZvgS44.Export

open NormVM.DeonticCore

def clusterId : String := "zvg_s44"
def statutoryCitation : String := "ZVG § 44 Abs. 1"

/-- Verdict from the three § 44 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (auctionInProgress bidCoversPriorRights bidCoversProcedureCosts : Bool) :
    StatutoryVerdict :=
  if auctionInProgress then
    (if bidCoversPriorRights && bidCoversProcedureCosts
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZvgS44.Export
