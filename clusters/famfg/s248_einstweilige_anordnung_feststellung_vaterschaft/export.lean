import NormVM.DeonticCore

-- Public verified interface for the FamFG § 248 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS248.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s248_einstweilige_anordnung_feststellung_vaterschaft"
def statutoryCitation : String := "FamFG § 248"

/-- Verdict from the three § 248 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (maintenanceClaimAgainstMan paternityNotEstablished paternityProceedingPending : Bool) :
    StatutoryVerdict :=
  if maintenanceClaimAgainstMan then
    (if !paternityNotEstablished || paternityProceedingPending
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS248.Export
