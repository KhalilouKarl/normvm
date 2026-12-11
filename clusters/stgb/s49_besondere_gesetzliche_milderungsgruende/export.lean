import NormVM.DeonticCore

-- Public verified interface for the StGB § 49 Abs. 1 Nr. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS49.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s49_besondere_gesetzliche_milderungsgruende"
def statutoryCitation : String := "StGB § 49 Abs. 1 Nr. 3"

/-- Verdict from the three elements, in the same order as manifest.json. -/
def evalVerdict (milderungEngaged erhoehtesMindestmass mindestmassZehnOderFuenfJahre : Bool) :
    StatutoryVerdict :=
  if milderungEngaged then
    (if erhoehtesMindestmass && mindestmassZehnOderFuenfJahre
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

end NormVM.Clusters.StgbS49.Export
