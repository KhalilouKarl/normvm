import NormVM.DeonticCore

-- Public verified interface for the FamFG § 154 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS154.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s154_verweisung_einseitiger_anderung_aufenthalts"
def statutoryCitation : String := "FamFG § 154 Satz 1"

/-- Verdict from the three § 154 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (unilateralRelocation otherParentLacksResidenceRight
    relocationNecessaryForProtection : Bool) : StatutoryVerdict :=
  if unilateralRelocation then
    (if !otherParentLacksResidenceRight && !relocationNecessaryForProtection
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS154.Export
