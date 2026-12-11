import NormVM.DeonticCore

-- Public verified interface for the BeamtStG § 47 Abs. 1 Dienstvergehen cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BeamtstgS47.Export

open NormVM.DeonticCore

def clusterId : String := "beamtstg_s47_nichterfuellung_pflichten"
def statutoryCitation : String := "BeamtStG § 47 Abs. 1"

/-- Verdict from the four § 47 Abs. 1 conditions, in the same order as core.lean. -/
def evalVerdict (isCivilServant dutyViolated culpable inServiceOrQualified : Bool) :
    StatutoryVerdict :=
  if isCivilServant then
    (if dutyViolated && culpable && inServiceOrQualified
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BeamtstgS47.Export
