import NormVM.DeonticCore

-- Public verified interface for the ArbZG § 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbzgS3Arbeitszeit.Export

open NormVM.DeonticCore

def clusterId : String := "arbzg_s3_arbeitszeit"
def statutoryCitation : String := "ArbZG § 3 Satz 1 und 2"

/-- Verdict from the § 3 inputs, in the same order as core.lean. -/
def evalVerdict (isEmployeeWorkday : Bool) (dailyHours : Int) (averagingCompliant : Bool) :
    StatutoryVerdict :=
  if isEmployeeWorkday then
    (if dailyHours ≤ 8 then StatutoryVerdict.holds
     else if (dailyHours ≤ 10) && averagingCompliant then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 8 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 9 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 8 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbzgS3Arbeitszeit.Export
