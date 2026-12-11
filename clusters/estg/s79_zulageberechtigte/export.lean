import NormVM.DeonticCore

-- Public verified interface for the EStG § 79 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS79.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s79"
def statutoryCitation : String := "EStG § 79 Satz 2"

/-- Verdict from the six § 79 Satz 2 elements, in element order as in manifest.json. -/
def evalVerdict (onlyOneSpouseBeneficiary notPermanentlySeparated bothEuEwrResidence
    otherSpouseContractExists : Bool) (otherSpouseContributionCents : Int)
    (payoutPhaseNotBegun : Bool) : StatutoryVerdict :=
  if onlyOneSpouseBeneficiary then
    (if notPermanentlySeparated && bothEuEwrResidence && otherSpouseContractExists
        && decide (6000 ≤ otherSpouseContributionCents) && payoutPhaseNotBegun
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true 6000 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true 5999 true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS79.Export
