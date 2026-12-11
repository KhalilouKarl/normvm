import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 4 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS4.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s4_verbot_diskriminierung"
def statutoryCitation : String := "TzBfG § 4 Abs. 1 Satz 1"

/-- Verdict from the four § 4 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (partTimeEmployee comparableFullTimeEmployee lessFavourableBecausePartTime objectiveReasonsJustify : Bool) :
    StatutoryVerdict :=
  if partTimeEmployee then
    (if comparableFullTimeEmployee && lessFavourableBecausePartTime && !objectiveReasonsJustify
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TzbfgS4.Export
