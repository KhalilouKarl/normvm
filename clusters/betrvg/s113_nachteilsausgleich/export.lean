import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 113 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS113.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s113_nachteilsausgleich"
def statutoryCitation : String := "BetrVG § 113 Abs. 2"

/-- Verdict from the three § 113 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (deviation economicDisadvantage withinTwelveMonths : Bool) :
    StatutoryVerdict :=
  if deviation then
    (if economicDisadvantage && withinTwelveMonths
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS113.Export
