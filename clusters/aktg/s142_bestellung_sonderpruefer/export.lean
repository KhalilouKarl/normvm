import NormVM.DeonticCore

-- Public verified interface for the AktG § 142 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS142.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s142_bestellung_sonderpruefer"
def statutoryCitation : String := "AktG § 142 Abs. 2"

/-- Verdict from the five § 142 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (hvRejectedApplication thresholdMet suspicionFacts periodInScope
    holdingPeriodProven : Bool) : StatutoryVerdict :=
  if hvRejectedApplication then
    (if thresholdMet && suspicionFacts && periodInScope && holdingPeriodProven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS142.Export
