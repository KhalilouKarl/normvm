import NormVM.DeonticCore

-- Public verified interface for the AktG § 33a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS33a.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s33a_sachgruendung_ohne_externe_gruendungspruefung"
def statutoryCitation : String := "AktG § 33a Abs. 1"

/-- Verdict from the four § 33a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (contributionInKind nr1ListedSecuritiesWeightedPrice
    nr2IndependentExpertFairValue nr2ValuationDateMaxSixMonths : Bool) : StatutoryVerdict :=
  if contributionInKind then
    (if nr1ListedSecuritiesWeightedPrice
        || (nr2IndependentExpertFairValue && nr2ValuationDateMaxSixMonths)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_holds_nr2_witness :
    evalVerdict true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS33a.Export
