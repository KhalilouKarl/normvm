import NormVM.DeonticCore

-- Public verified interface for the ZPO § 348a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS348a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s348a_obligatorischer_einzelrichter"
def statutoryCitation : String := "ZPO § 348a Abs. 1 Satz 1"

/-- Verdict from the four § 348a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (originarySingleJudgeAbsent noSpecialDifficulties noFundamentalSignificance
    notMeritsHeardAtMainHearing : Bool) : StatutoryVerdict :=
  if originarySingleJudgeAbsent then
    (if noSpecialDifficulties && noFundamentalSignificance && notMeritsHeardAtMainHearing
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS348a.Export
