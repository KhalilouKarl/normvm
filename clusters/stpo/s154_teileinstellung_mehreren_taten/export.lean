import NormVM.DeonticCore

-- Public verified interface for the StPO § 154 Abs. 1 cluster (Teileinstellung bei mehreren Taten).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS154.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s154_teileinstellung_mehreren_taten"
def statutoryCitation : String := "StPO § 154 Abs. 1"

/-- Verdict from the four § 154 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (otherActSanction notConsiderable noTimelyJudgment sufficientEffect : Bool) :
    StatutoryVerdict :=
  if otherActSanction then
    (if notConsiderable || (noTimelyJudgment && sufficientEffect)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StpoS154.Export
