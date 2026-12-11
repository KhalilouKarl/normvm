import NormVM.DeonticCore

-- Public verified interface for the EStG § 4i cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS4i.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s4i"
def statutoryCitation : String := "EStG § 4i"

/-- Verdict from the three § 4i elements, in the same order as core.lean. -/
def evalVerdict (reducesForeignTaxBase reducesSameTaxpayerIncome incomeTaxedInBothStates : Bool) :
    StatutoryVerdict :=
  if reducesForeignTaxBase then
    (if reducesSameTaxpayerIncome && incomeTaxedInBothStates
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS4i.Export
