import NormVM.DeonticCore

-- Public verified interface for the StVG § 24a Abs. 1a THC-Grenzwert cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StvgS24a.Export

open NormVM.DeonticCore

def clusterId : String := "stvg_s24a_0_5_promille_grenze"
def statutoryCitation : String := "StVG § 24a Abs. 1a"

/-- Verdict from the three modelled conditions, in the same order as core.lean. -/
def evalVerdict (drivesMotorVehicleInRoadTraffic intentionallyOrNegligently thcAtLeastThreshold : Bool) :
    StatutoryVerdict :=
  if drivesMotorVehicleInRoadTraffic then
    (if intentionallyOrNegligently && thcAtLeastThreshold
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.StvgS24a.Export
