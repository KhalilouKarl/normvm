import NormVM.DeonticCore

-- Public verified interface for the VwGO § 151 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS151.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s151"
def statutoryCitation : String := "VwGO § 151"

/-- Verdict from the three § 151 elements, in the same order as core.lean. -/
def evalVerdict (decisionByDelegate withinDeadline filedInForm : Bool) : StatutoryVerdict :=
  if decisionByDelegate then
    (if withinDeadline && filedInForm then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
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

end NormVM.Clusters.VwgoS151.Export
