import NormVM.DeonticCore

-- Public verified interface for the EStG § 57 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS57.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s57_besondere_anwendungsregeln_aus_anlass"
def statutoryCitation : String := "EStG § 57 Abs. 1"

/-- Verdict from the three § 57 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (concernsListedProvision realizedInGebiet : Bool) (realizedDate : Int) :
    StatutoryVerdict :=
  if concernsListedProvision then
    (if realizedInGebiet && decide (realizedDate > 19901231)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 19950615 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 19850101 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 20260101 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS57.Export
