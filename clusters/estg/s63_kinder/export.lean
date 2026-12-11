import NormVM.DeonticCore

-- Public verified interface for the EStG § 63 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS63.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s63_kinder"
def statutoryCitation : String := "EStG § 63 Abs. 1"

/-- Verdict from the four § 63 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (listedChildCategory identifiedForConsideration residenceOrHousehold
    bkggS2Abs4Child : Bool) : StatutoryVerdict :=
  if listedChildCategory then
    (if identifiedForConsideration && residenceOrHousehold && !bkggS2Abs4Child
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS63.Export
