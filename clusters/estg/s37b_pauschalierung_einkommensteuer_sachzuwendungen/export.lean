import NormVM.DeonticCore

-- Public verified interface for the EStG § 37b Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS37b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s37b"
def statutoryCitation : String := "EStG § 37b Abs. 1"

/-- Verdict from the three § 37b Abs. 1 elements, in the same order as core.lean. Amounts in cents. -/
def evalVerdict (inKindBusinessBenefit : Bool) (recipientYearExpensesCents singleGiftExpensesCents : Int) :
    StatutoryVerdict :=
  if inKindBusinessBenefit then
    (if decide (recipientYearExpensesCents ≤ 1000000)
        && decide (singleGiftExpensesCents ≤ 1000000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 500000 100000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 1000000 1000001 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS37b.Export
