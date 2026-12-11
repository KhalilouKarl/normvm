import NormVM.DeonticCore

-- Public verified interface for the StBerG § 48 Abs. 1 Nr. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS48.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s48_wiederbestellung"
def statutoryCitation : String := "StBerG § 48 Abs. 1 Nr. 3"

/-- Verdict from the three § 48 Abs. 1 Nr. 3 elements, in the same order as core.lean. -/
def evalVerdict (formerStb widerrufNach46 gruendeEntfallen : Bool) : StatutoryVerdict :=
  if formerStb then
    (if widerrufNach46 && gruendeEntfallen then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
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

end NormVM.Clusters.StbergS48.Export
