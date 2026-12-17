import NormVM.DeonticCore

-- Public verified interface for the JVEG § 4 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.JvegS4.Export

open NormVM.DeonticCore

def clusterId : String := "jveg_s4_gerichtliche_festsetzung_beschwerde"
def statutoryCitation : String := "JVEG § 4 Abs. 3"

/-- Verdict from the four elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (beschlussNachAbs1 beschwerdeberechtigt : Bool) (wertBeschwerdegegenstand : Int)
    (grundsatzZugelassen : Bool) : StatutoryVerdict :=
  if beschlussNachAbs1 then
    (if beschwerdeberechtigt && (decide (wertBeschwerdegegenstand > 30000) || grundsatzZugelassen)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 30001 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 30000 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 30001 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.JvegS4.Export
