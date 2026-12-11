import NormVM.DeonticCore

-- Public verified interface for the AktG § 111b Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS111b.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s111b"
def statutoryCitation : String := "AktG § 111b Abs. 1"

/-- Verdict from the three § 111b Abs. 1 elements, in the same order as core.lean.
    Amounts in EUR cents; 1,5 Prozent is written as value * 1000 > asset sum * 15. -/
def evalVerdict (listedRelatedPartyTransaction : Bool) (transactionValueCents assetSumCents : Int) :
    StatutoryVerdict :=
  if listedRelatedPartyTransaction then
    (if transactionValueCents * 1000 > assetSumCents * 15
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 200000000 10000000000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 50000000 10000000000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 200000000 10000000000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS111b.Export
