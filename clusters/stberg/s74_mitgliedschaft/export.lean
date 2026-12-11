import NormVM.DeonticCore

-- Public verified interface for the StBerG § 74 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS74.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s74_mitgliedschaft"
def statutoryCitation : String := "StBerG § 74 Abs. 3"

/-- Verdict from the three § 74 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (recognizedBag hasInlandSeat recognizedByThisChamber : Bool) : StatutoryVerdict :=
  if recognizedBag then
    (if !hasInlandSeat && recognizedByThisChamber
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS74.Export
