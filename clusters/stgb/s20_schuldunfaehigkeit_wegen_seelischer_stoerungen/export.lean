import NormVM.DeonticCore

-- Public verified interface for the StGB § 20 cluster (Schuldunfähigkeit wegen seelischer Störungen).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS20.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s20_schuldunfaehigkeit_wegen_seelischer_stoerungen"
def statutoryCitation : String := "StGB § 20"

/-- Verdict from the four § 20 elements, in the same order as the manifest elements. -/
def evalVerdict (bei_tatbegehung eingangsmerkmal wegen_eingangsmerkmal einsicht_oder_steuerung_unfaehig : Bool) :
    StatutoryVerdict :=
  if eingangsmerkmal then
    (if bei_tatbegehung && eingangsmerkmal && wegen_eingangsmerkmal && einsicht_oder_steuerung_unfaehig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS20.Export
