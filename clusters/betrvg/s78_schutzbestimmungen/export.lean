import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 78 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS78.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s78_schutzbestimmungen"
def statutoryCitation : String := "BetrVG § 78 Satz 1"

/-- Verdict from the three § 78 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (protectedBodyMember inExerciseOfActivity disturbedOrHindered : Bool) :
    StatutoryVerdict :=
  if protectedBodyMember then
    (if inExerciseOfActivity && disturbedOrHindered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS78.Export
