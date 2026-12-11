import NormVM.DeonticCore

-- Public verified interface for the FamFG § 58 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS58.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s58_statthaftigkeit_beschwerde"
def statutoryCitation : String := "FamFG § 58 Abs. 1"

/-- Verdict from the five elements, in the same order as the manifest element list. -/
def evalVerdict (angelegenheitNachFamfg endentscheidung ersterRechtszug agOderLg keineAndereBestimmung : Bool) :
    StatutoryVerdict :=
  if angelegenheitNachFamfg then
    (if endentscheidung && ersterRechtszug && agOderLg && keineAndereBestimmung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS58.Export
