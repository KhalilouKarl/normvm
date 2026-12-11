import NormVM.DeonticCore

-- Public verified interface for the StGB § 67d Abs. 6 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS67d.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s67d_dauer_unterbringung"
def statutoryCitation : String := "StGB § 67d Abs. 6 Satz 1"

/-- Verdict from the three conditions, in the same order as core.lean. -/
def evalVerdict (psychBegun courtFinding premisesGoneOrDisproportionate : Bool) :
    StatutoryVerdict :=
  if psychBegun then
    (if courtFinding && premisesGoneOrDisproportionate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS67d.Export
