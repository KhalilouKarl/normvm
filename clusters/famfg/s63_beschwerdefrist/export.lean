import NormVM.DeonticCore

-- Public verified interface for the FamFG § 63 Abs. 1 Beschwerdefrist cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS63Beschwerdefrist.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s63_beschwerdefrist"
def statutoryCitation : String := "FamFG § 63 Abs. 1"

/-- Verdict from the scope gate, the filing day and the last day of the period (day numbers). -/
def evalVerdict (isExpedited2w : Bool) (filingDay periodEndDay : Int) : StatutoryVerdict :=
  if isExpedited2w then
    StatutoryVerdict.silent
  else if filingDay ≤ periodEndDay then
    StatutoryVerdict.holds
  else
    StatutoryVerdict.negated

theorem export_holds_witness :
    evalVerdict false 20489 20489 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict false 20490 20489 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true 20472 20489 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS63Beschwerdefrist.Export
