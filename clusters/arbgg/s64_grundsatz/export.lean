import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 64 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS64.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s64_grundsatz"
def statutoryCitation : String := "ArbGG § 64 Abs. 2"

/-- Verdict from the five § 64 Abs. 2 elements, in the same order as the manifest elements. -/
def evalVerdict (appealAgainstArbgJudgment admittedInJudgment : Bool) (beschwerdewertCents : Int)
    (employmentDispute defaultJudgmentAppeal : Bool) : StatutoryVerdict :=
  if appealAgainstArbgJudgment then
    (if admittedInJudgment || decide (60000 < beschwerdewertCents) || employmentDispute || defaultJudgmentAppeal
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 0 false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 60000 false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 100000000 true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS64.Export
