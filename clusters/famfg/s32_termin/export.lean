import NormVM.DeonticCore

-- Public verified interface for the FamFG § 32 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS32.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s32_termin"
def statutoryCitation : String := "FamFG § 32 Abs. 3 Satz 1"

/-- Verdict from the three § 32 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (videoRequestedOrExOfficio suitableCase sufficientCapacity : Bool) :
    StatutoryVerdict :=
  if videoRequestedOrExOfficio then
    (if suitableCase && sufficientCapacity then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS32.Export
