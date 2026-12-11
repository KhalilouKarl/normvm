import NormVM.DeonticCore

-- Public verified interface for the VwGO § 56a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS56a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s56a"
def statutoryCitation : String := "VwGO § 56a Abs. 1 Satz 1"

/-- Verdict from the two § 56a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (sameNoticesRequired : Bool) (recipientCount : Int) : StatutoryVerdict :=
  if sameNoticesRequired then
    (if 50 < recipientCount then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 51 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 50 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS56a.Export
