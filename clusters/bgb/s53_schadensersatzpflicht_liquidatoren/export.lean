import NormVM.DeonticCore

-- Public verified interface for the BGB § 53 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS53.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s53_schadensersatzpflicht_liquidatoren"
def statutoryCitation : String := "BGB § 53"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (pflichtverletzung : Bool) (ausantwortungVorBefriedigung : Bool) (verschulden : Bool) :
    StatutoryVerdict :=
  if (pflichtverletzung || ausantwortungVorBefriedigung) then
    (if verschulden then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS53.Export
