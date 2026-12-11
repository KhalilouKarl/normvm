import NormVM.DeonticCore

-- Public verified interface for the AktG § 52 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS52.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s52_nachgruendung"
def statutoryCitation : String := "AktG § 52 Abs. 1"

/-- Verdict from the five AktG § 52 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (acquisitionContract counterpartyFounderOrMajorShareholder
    compensationExceedsTenthOfCapital concludedWithinFirstTwoYears excludedAbs9Case : Bool) :
    StatutoryVerdict :=
  if acquisitionContract then
    (if counterpartyFounderOrMajorShareholder && compensationExceedsTenthOfCapital
        && concludedWithinFirstTwoYears && !excludedAbs9Case
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS52.Export
