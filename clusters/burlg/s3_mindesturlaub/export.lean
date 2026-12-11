import NormVM.DeonticCore

-- Public verified interface for the BUrlG § 3 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BurlgS3Mindesturlaub.Export

open NormVM.DeonticCore

def clusterId : String := "burlg_s3_mindesturlaub"
def statutoryCitation : String := "BUrlG § 3 Abs. 1"

/-- Verdict from the § 3 Abs. 1 inputs, in the same order as core.lean. -/
def evalVerdict (inScope : Bool) (annualLeaveDays : Int) : StatutoryVerdict :=
  if inScope then
    (if 24 ≤ annualLeaveDays then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 24 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 20 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 24 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BurlgS3Mindesturlaub.Export
