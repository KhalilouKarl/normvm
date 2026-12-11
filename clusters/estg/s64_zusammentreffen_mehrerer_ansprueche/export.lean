import NormVM.DeonticCore

-- Public verified interface for the EStG § 64 Abs. 3 Satz 1 and 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS64.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s64_zusammentreffen_mehrerer_ansprueche"
def statutoryCitation : String := "EStG § 64 Abs. 3 Satz 1 und 2"

/-- Verdict from the three § 64 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (childOutsideHousehold : Bool) (ownRenteCents highestOtherRenteCents : Int) :
    StatutoryVerdict :=
  if childOutsideHousehold && decide (ownRenteCents ≠ highestOtherRenteCents) then
    (if decide (highestOtherRenteCents < ownRenteCents) then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 50000 30000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 20000 30000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 50000 30000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS64.Export
