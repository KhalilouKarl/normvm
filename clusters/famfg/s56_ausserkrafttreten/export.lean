import NormVM.DeonticCore

-- Public verified interface for the FamFG § 56 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS56.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s56_ausserkrafttreten"
def statutoryCitation : String := "FamFG § 56 Abs. 2 Satz 1"

/-- Verdict from the five FamFG § 56 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (applicationBasedProceedings applicationWithdrawn applicationFinalDismissal
    mainMatterJointlySettled mainMatterSettledOtherwise : Bool) : StatutoryVerdict :=
  if applicationBasedProceedings then
    (if applicationWithdrawn || applicationFinalDismissal || mainMatterJointlySettled
        || mainMatterSettledOtherwise
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS56.Export
