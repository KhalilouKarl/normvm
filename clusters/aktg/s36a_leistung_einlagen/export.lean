import NormVM.DeonticCore

-- Public verified interface for the AktG § 36a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS36a.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s36a_leistung_einlagen"
def statutoryCitation : String := "AktG § 36a Abs. 1 Satz 1"

/-- Verdict from the three § 36a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (cashContribution : Bool) (calledAmountCents lowestIssueAmountCents : Int) :
    StatutoryVerdict :=
  if cashContribution then
    (if 4 * calledAmountCents ≥ lowestIssueAmountCents
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 2500 10000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 2499 10000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS36a.Export
