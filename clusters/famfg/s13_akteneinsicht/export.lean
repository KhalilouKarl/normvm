import NormVM.DeonticCore

-- Public verified interface for the FamFG § 13 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS13.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s13_akteneinsicht"
def statutoryCitation : String := "FamFG § 13 Abs. 2"

/-- Verdict from the four § 13 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (nonPartyRequester legitimateInterestCredible protectedInterestsOpposed
    case1758Bgb : Bool) : StatutoryVerdict :=
  if nonPartyRequester then
    (if legitimateInterestCredible && !protectedInterestsOpposed && !case1758Bgb
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS13.Export
