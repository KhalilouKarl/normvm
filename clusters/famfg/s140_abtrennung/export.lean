import NormVM.DeonticCore

-- Public verified interface for the FamFG § 140 Abs. 2 Nr. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS140.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s140_abtrennung"
def statutoryCitation : String := "FamFG § 140 Abs. 2 Nr. 4"

/-- Verdict from the four § 140 Abs. 2 Nr. 4 elements, in the same order as core.lean. -/
def evalVerdict (vaFolgesache threeMonthsElapsed bothSpousesCooperated bothRequestSeparation : Bool) :
    StatutoryVerdict :=
  if vaFolgesache then
    (if threeMonthsElapsed && bothSpousesCooperated && bothRequestSeparation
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

end NormVM.Clusters.FamfgS140.Export
