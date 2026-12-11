import NormVM.DeonticCore

-- Public verified interface for the VersAusglG § 18 Abs. 1 and Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VersausglgS18.Export

open NormVM.DeonticCore

def clusterId : String := "versausglg_s18_geringfuegigkeit"
def statutoryCitation : String := "VersAusglG § 18 Abs. 1 und Abs. 3"

/-- Verdict from the three elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (anrechteGleicherArt rentenbetragBezugsgroesse : Bool) (wertdifferenzBps : Int) :
    StatutoryVerdict :=
  if anrechteGleicherArt then
    (if (rentenbetragBezugsgroesse && decide (wertdifferenzBps ≤ 100))
        || (!rentenbetragBezugsgroesse && decide (wertdifferenzBps ≤ 12000))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false 5000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 5000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 5000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VersausglgS18.Export
