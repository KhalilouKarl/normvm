import NormVM.DeonticCore

-- Public verified interface for the StGB § 266 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS266.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s266_untreue"
def statutoryCitation : String := "StGB § 266 Abs. 1"

/-- Verdict from the three § 266 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (powerOrDuty misuseOrBreach damageToPrincipal : Bool) : StatutoryVerdict :=
  if powerOrDuty then
    (if misuseOrBreach && damageToPrincipal then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.StgbS266.Export
