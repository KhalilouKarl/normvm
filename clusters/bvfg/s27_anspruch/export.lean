import NormVM.DeonticCore

-- Public verified interface for the BVFG § 27 Abs. 1 Satz 1 Aufnahmebescheid cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BvfgS27.Export

open NormVM.DeonticCore

def clusterId : String := "bvfg_s27_anspruch"
def statutoryCitation : String := "BVFG § 27 Absatz 1 Satz 1"

/-- Verdict from the four § 27 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (antragGestellt wohnsitzAussiedlungsgebiet staendigerAufenthaltBegruendet
    spaetaussiedlerVoraussetzungen : Bool) : StatutoryVerdict :=
  if antragGestellt then
    (if wohnsitzAussiedlungsgebiet && staendigerAufenthaltBegruendet && spaetaussiedlerVoraussetzungen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BvfgS27.Export
