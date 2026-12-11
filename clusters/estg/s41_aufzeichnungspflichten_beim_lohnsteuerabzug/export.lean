import NormVM.DeonticCore

-- Public verified interface for the EStG § 41 Abs. 1 Satz 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS41.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s41_aufzeichnungspflichten_beim_lohnsteuerabzug"
def statutoryCitation : String := "EStG § 41 Abs. 1 Satz 5"

/-- Verdict from the three § 41 Abs. 1 Satz 5 elements, in the same order as core.lean. -/
def evalVerdict (duringEmployment inSatz4Case : Bool) (lapsedWorkingDays : Int) :
    StatutoryVerdict :=
  if duringEmployment then
    (if !inSatz4Case && decide (5 ≤ lapsedWorkingDays)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false 5 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 4 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 5 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS41.Export
