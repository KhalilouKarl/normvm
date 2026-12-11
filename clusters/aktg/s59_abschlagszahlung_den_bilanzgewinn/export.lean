import NormVM.DeonticCore

-- Public verified interface for the AktG § 59 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS59.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s59_abschlagszahlung_den_bilanzgewinn"
def statutoryCitation : String := "AktG § 59 Abs. 2"

/-- Verdict from the five AktG § 59 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (advancePaymentMade preliminaryProfitShown : Bool)
    (advanceAmountCents remainingProfitCents priorYearProfitCents : Int) : StatutoryVerdict :=
  if advancePaymentMade then
    (if preliminaryProfitShown
        && decide (2 * advanceAmountCents ≤ remainingProfitCents)
        && decide (2 * advanceAmountCents ≤ priorYearProfitCents)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 5000 10000 12000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 5001 10000 12000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 9999 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS59.Export
