import NormVM.DeonticCore

-- Public verified interface for the StGB § 21 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS21.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s21_verminderte_schuldfaehigkeit"
def statutoryCitation : String := "StGB § 21"

/-- Verdict from the four § 21 elements, in the same order as core.lean. -/
def evalVerdict (capacityReduced causeInS20Ground atTimeOfAct reductionConsiderable : Bool) :
    StatutoryVerdict :=
  if capacityReduced then
    (if causeInS20Ground && atTimeOfAct && reductionConsiderable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS21.Export
