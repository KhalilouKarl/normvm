import NormVM.DeonticCore

-- Public verified interface for the IfSG § 49 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS49.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s49_anzeigepflichten"
def statutoryCitation : String := "IfSG § 49 Abs. 2"

/-- Verdict from the two § 49 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (daysNoticeToStart : Int) (authorityConsent : Bool) : StatutoryVerdict :=
  if daysNoticeToStart < 30 then
    (if authorityConsent then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness : evalVerdict 29 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness : evalVerdict 10 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness : evalVerdict 45 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS49.Export
