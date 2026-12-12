import NormVM.DeonticCore

-- Public verified interface for the BetrAVG § 4 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetravgS4.Export

open NormVM.DeonticCore

def clusterId : String := "betravg_s4_ubertragung"
def statutoryCitation : String := "BetrAVG § 4 Abs. 3 Satz 1"

/-- Verdict from the four § 4 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (employeeDemandsTransfer demandWithinOneYear implementedViaFund valueWithinBbg : Bool) :
    StatutoryVerdict :=
  if employeeDemandsTransfer then
    (if demandWithinOneYear && implementedViaFund && valueWithinBbg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetravgS4.Export
