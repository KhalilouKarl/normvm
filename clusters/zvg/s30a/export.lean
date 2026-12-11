import NormVM.DeonticCore

-- Public verified interface for the ZVG § 30a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZvgS30a.Export

open NormVM.DeonticCore

def clusterId : String := "zvg_s30a"
def statutoryCitation : String := "ZVG § 30a Abs. 1"

/-- Verdict from the three § 30a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (debtorApplication auctionAvoidanceProspect equitableStay : Bool) :
    StatutoryVerdict :=
  if debtorApplication then
    (if auctionAvoidanceProspect && equitableStay
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZvgS30a.Export
