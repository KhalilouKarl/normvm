import NormVM.DeonticCore

-- Public verified interface for the ZVG § 45 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZvgS45.Export

open NormVM.DeonticCore

def clusterId : String := "zvg_s45"
def statutoryCitation : String := "ZVG § 45 Abs. 1"

/-- Verdict from the five § 45 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (rightAtMinimumBid apparentInGrundbuch timelyRegistered creditorObjects glaubhaftGemacht : Bool) :
    StatutoryVerdict :=
  if rightAtMinimumBid then
    (if apparentInGrundbuch || (timelyRegistered && (!creditorObjects || glaubhaftGemacht))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZvgS45.Export
