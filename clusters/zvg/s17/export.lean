import NormVM.DeonticCore

-- Public verified interface for the ZVG § 17 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZvgS17.Export

open NormVM.DeonticCore

def clusterId : String := "zvg_s17"
def statutoryCitation : String := "ZVG § 17 Abs. 1"

/-- Verdict from the three § 17 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (auctionOrderRequested debtorRegisteredOwner debtorHeirOfRegisteredOwner : Bool) :
    StatutoryVerdict :=
  if auctionOrderRequested then
    (if debtorRegisteredOwner || debtorHeirOfRegisteredOwner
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

end NormVM.Clusters.ZvgS17.Export
