import NormVM.DeonticCore

-- Public verified interface for the EStG § 10g Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS10g.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s10g_steuerbeguenstigung_schutzwuerdige_kulturgueter_weder"
def statutoryCitation : String := "EStG § 10g Abs. 1"

/-- Verdict from the five § 10g Abs. 1 elements, in the same order as core.lean and manifest.json. -/
def evalVerdict (eigeneAufwendungenKulturgut kulturgutImSinneSatz2 zugangGewaehrt
    zwingendeGruendeEntgegen massnahmeErforderlichAbgestimmt : Bool) : StatutoryVerdict :=
  if eigeneAufwendungenKulturgut then
    (if kulturgutImSinneSatz2 && (zugangGewaehrt || zwingendeGruendeEntgegen)
        && massnahmeErforderlichAbgestimmt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS10g.Export
