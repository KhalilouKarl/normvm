import NormVM.DeonticCore

-- Public verified interface for the StVG § 17 Abs. 3 cluster (unabwendbares Ereignis).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StvgS17.Export

open NormVM.DeonticCore

def clusterId : String := "stvg_s17_schadensverursachung_durch_mehrere_kraftfahrzeuge"
def statutoryCitation : String := "StVG § 17 Abs. 3 in Verbindung mit Abs. 1 und 2"

/-- Verdict from the five elements, in the same order as manifest.json tatbestand.elements.
    Trigger: E1 and E2. Holds: E3 and E4 and E5. -/
def evalVerdict (multiVehicleDamage holdersLiableToThirdParty unavoidableEvent
    notVehicleDefectBased dueCareObservedBoth : Bool) : StatutoryVerdict :=
  if multiVehicleDamage && holdersLiableToThirdParty then
    (if unavoidableEvent && notVehicleDefectBased && dueCareObservedBoth
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StvgS17.Export
