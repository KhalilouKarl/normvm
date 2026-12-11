import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 36 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS36.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s36_nebenbestimmungen_verwaltungsakt"
def statutoryCitation : String := "VwVfG § 36 Abs. 1 Satz 1"

/-- Verdict from the three § 36 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (claimExists nebenbestimmungAttached legitimateBasis : Bool) :
    StatutoryVerdict :=
  if claimExists && nebenbestimmungAttached then
    (if legitimateBasis then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.VwvfgS36.Export
