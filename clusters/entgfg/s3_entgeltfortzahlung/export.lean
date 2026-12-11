import NormVM.DeonticCore

-- Public verified interface for the EntgFG § 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EntgfgS3Entgeltfortzahlung.Export

open NormVM.DeonticCore

def clusterId : String := "entgfg_s3_entgeltfortzahlung"
def statutoryCitation : String := "EntgFG § 3 Abs. 1 und Satz 2"

/-- Verdict from the § 3 inputs, in the same order as core.lean. -/
def evalVerdict (isEmployee illnessWithoutFault repeatIllness sixMonthsWithoutSameIllness
    twelveMonthsSinceFirstIncapacity : Bool) (incapacityWeeks : Int) : StatutoryVerdict :=
  if isEmployee then
    (if (illnessWithoutFault && ((!repeatIllness) || (sixMonthsWithoutSameIllness || twelveMonthsSinceFirstIncapacity)))
        && (incapacityWeeks ≤ 6)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false 6 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false false 3 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false false 6 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EntgfgS3Entgeltfortzahlung.Export
