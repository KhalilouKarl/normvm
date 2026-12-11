import NormVM.DeonticCore

-- Public verified interface for the OWiG § 17 Abs. 4 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Owig1968S17.Export

open NormVM.DeonticCore

def clusterId : String := "owig_1968_s17_hoehe_geldbusse"
def statutoryCitation : String := "OWiG § 17 Abs. 4 Satz 1 und 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (vorteilCent : Int) (hoechstmassCent : Int) :
    StatutoryVerdict :=
  if decide (vorteilCent > 0) then
    (if decide ((vorteilCent - hoechstmassCent) ≥ 0) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict 1 0 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict 1 2 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Owig1968S17.Export
