import NormVM.DeonticCore

-- Public verified interface for the AktG § 122 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS122.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s122_einberufung_verlangen_einer_minderheit"
def statutoryCitation : String := "AktG § 122 Abs. 1"

/-- Verdict from the six § 122 Abs. 1 elements, in the same order as manifest.json. -/
def evalVerdict (convocationDemanded shareholdingReachesTwentieth demandWrittenWithPurposeReasons
    demandAddressedToBoard : Bool) (holdingPeriodDays : Int) (heldUntilBoardDecision : Bool) :
    StatutoryVerdict :=
  if convocationDemanded = true then
    (if shareholdingReachesTwentieth = true ∧ demandWrittenWithPurposeReasons = true
        ∧ demandAddressedToBoard = true ∧ 90 ≤ holdingPeriodDays
        ∧ heldUntilBoardDecision = true
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true 90 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false 10 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS122.Export
