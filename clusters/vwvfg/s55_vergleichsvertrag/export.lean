import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 55 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS55.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s55_vergleichsvertrag"
def statutoryCitation : String := "VwVfG § 55"

/-- Verdict from the three § 55 elements, in the same order as manifest.tatbestand. -/
def evalVerdict (uncertaintyExists resolvedByMutualConcession authorityDeemsExpedient : Bool) :
    StatutoryVerdict :=
  if uncertaintyExists then
    (if resolvedByMutualConcession && authorityDeemsExpedient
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

end NormVM.Clusters.VwvfgS55.Export
