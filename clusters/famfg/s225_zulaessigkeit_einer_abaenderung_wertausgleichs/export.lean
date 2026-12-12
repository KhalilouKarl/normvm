import NormVM.DeonticCore

-- Public verified interface for the FamFG § 225 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS225.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s225"
def statutoryCitation : String := "FamFG § 225 Abs. 2"

/-- Verdict from the four § 225 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (changeAfterEhezeit affectsAusgleichswert materialValueChange onApplication : Bool) :
    StatutoryVerdict :=
  if changeAfterEhezeit then
    (if affectsAusgleichswert && materialValueChange && onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS225.Export
