import NormVM.DeonticCore

-- Public verified interface for the StVG § 7 Abs. 1 Halterhaftung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StvgS7Halterhaftung.Export

open NormVM.DeonticCore

def clusterId : String := "stvg_s7_halterhaftung"
def statutoryCitation : String := "StVG § 7 Abs. 1"

/-- Verdict from the operation gate, the harm element and the Halter element,
    in the same logic as core.lean. -/
def evalVerdict (vehicleOperation protectedHarm isHalter : Bool) : StatutoryVerdict :=
  if vehicleOperation then
    (if protectedHarm && isHalter then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StvgS7Halterhaftung.Export
