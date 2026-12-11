import NormVM.DeonticCore

-- Public verified interface for the EStG § 48a Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS48a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s48a_verfahren"
def statutoryCitation : String := "EStG § 48a Abs. 3"

/-- Verdict from the three § 48a Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (withholdingUnderpaid freistellungAtPayment certificateFraudKnown : Bool) :
    StatutoryVerdict :=
  if withholdingUnderpaid then
    (if (!freistellungAtPayment) || certificateFraudKnown
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS48a.Export
