import NormVM.DeonticCore

-- Public verified interface for the SG § 55 Abs. 3 (Entlassung auf Antrag) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SgS55.Export

open NormVM.DeonticCore

def clusterId : String := "sg_s55_entlassung"
def statutoryCitation : String := "SG § 55 Abs. 3"

/-- Verdict from the three § 55 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (antragGestellt besondereHaerte persoenlicheGruende : Bool) :
    StatutoryVerdict :=
  if antragGestellt then
    (if besondereHaerte && persoenlicheGruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SgS55.Export
