import NormVM.DeonticCore

-- Public verified interface for the VwGO § 89 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS89.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s89"
def statutoryCitation : String := "VwGO § 89 Abs. 1"

/-- Verdict from the three § 89 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (counterclaimAtCourtOfAction counterclaimConnected otherCourtUnder52Nr1 : Bool) :
    StatutoryVerdict :=
  if counterclaimAtCourtOfAction then
    (if counterclaimConnected && !otherCourtUnder52Nr1
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS89.Export
