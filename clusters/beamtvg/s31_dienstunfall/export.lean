import NormVM.DeonticCore

-- Public verified interface for the BeamtVG § 31 Abs. 1 Satz 1 Dienstunfall cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BeamtvgS31.Export

open NormVM.DeonticCore

def clusterId : String := "beamtvg_s31_dienstunfall"
def statutoryCitation : String := "BeamtVG § 31 Abs. 1 Satz 1"

/-- Verdict from the five conditions, in element order of manifest.json. -/
def evalVerdict (aeussere_einwirkung ploetzlich ort_zeit_bestimmbar koerperschaden
    in_ausuebung_des_dienstes : Bool) : StatutoryVerdict :=
  if koerperschaden then
    (if aeussere_einwirkung && ploetzlich && ort_zeit_bestimmbar && in_ausuebung_des_dienstes
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BeamtvgS31.Export
