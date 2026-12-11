import NormVM.DeonticCore

-- Public verified interface for the AktG § 89 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS89.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s89_kreditgewaehrung_an_vorstandsmitglieder"
def statutoryCitation : String := "AktG § 89 Abs. 1"

/-- Verdict from the six § 89 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (creditGranted loanExceedsMonthlySalary supervisoryBoardResolution
    resolutionCoversSpecificLoans resolutionWithinThreeMonths
    resolutionRegulatesInterestAndRepayment : Bool) : StatutoryVerdict :=
  if creditGranted && loanExceedsMonthlySalary then
    (if supervisoryBoardResolution && resolutionCoversSpecificLoans
        && resolutionWithinThreeMonths && resolutionRegulatesInterestAndRepayment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS89.Export
