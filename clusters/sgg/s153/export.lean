import NormVM.DeonticCore

-- Public verified interface for the SGG § 153 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS153.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s153"
def statutoryCitation : String := "SGG § 153 Abs. 4"

/-- Verdict from the five § 153 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (appealBeforeLsg unanimousUnfounded oralHearingNotRequired partiesHeardBeforehand
    excluded105Abs2Case : Bool) : StatutoryVerdict :=
  if appealBeforeLsg then
    (if unanimousUnfounded && oralHearingNotRequired && partiesHeardBeforehand
        && !excluded105Abs2Case
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS153.Export
