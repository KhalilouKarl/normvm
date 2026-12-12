import NormVM.DeonticCore

-- Public verified interface for the EStG § 3c Abs. 4 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS3c.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s3c_anteilige_abzuege"
def statutoryCitation : String := "EStG § 3c Abs. 4 Satz 1 und 2"

/-- Verdict from the three § 3c Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (taxFreeRestructuringGain directEconomicLink lapsingLossCarryforwardIncrease : Bool) :
    StatutoryVerdict :=
  if taxFreeRestructuringGain then
    (if directEconomicLink && !lapsingLossCarryforwardIncrease
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS3c.Export
