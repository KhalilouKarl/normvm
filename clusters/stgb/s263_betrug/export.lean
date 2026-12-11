import NormVM.DeonticCore

-- Public verified interface for the StGB § 263 Abs. 1 Betrug cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS263.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s263_betrug"
def statutoryCitation : String := "StGB § 263 Abs. 1"

/-- Verdict from the four § 263 Abs. 1 elements, in the same order as the manifest elements. -/
def evalVerdict (intentUnlawfulGain deceptionAct errorInduced propertyDamage : Bool) :
    StatutoryVerdict :=
  if deceptionAct then
    (if intentUnlawfulGain && deceptionAct && errorInduced && propertyDamage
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

end NormVM.Clusters.StgbS263.Export
