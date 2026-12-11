import NormVM.DeonticCore

-- Public verified interface for the FamFG § 18 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS18.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s18_antrag_wiedereinsetzung"
def statutoryCitation : String := "FamFG § 18 Abs. 1"

/-- Verdict from the four § 18 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (obstacle_ceased rb_begruendung_obstacle filed_within_two_weeks
    filed_within_one_month : Bool) : StatutoryVerdict :=
  if obstacle_ceased then
    (if (!rb_begruendung_obstacle && filed_within_two_weeks)
        || (rb_begruendung_obstacle && filed_within_one_month)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS18.Export
