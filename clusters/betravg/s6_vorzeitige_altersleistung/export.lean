import NormVM.DeonticCore

-- Public verified interface for the BetrAVG § 6 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetravgS6.Export

open NormVM.DeonticCore

def clusterId : String := "betravg_s6_vorzeitige_altersleistung"
def statutoryCitation : String := "BetrAVG § 6 Satz 1"

/-- Verdict from the three § 6 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (fullPensionClaimed employeeRequests waitingPeriodAndPrerequisitesMet : Bool) :
    StatutoryVerdict :=
  if fullPensionClaimed then
    (if employeeRequests && waitingPeriodAndPrerequisitesMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetravgS6.Export
