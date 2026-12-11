import NormVM.DeonticCore

-- Public verified interface for the VwGO § 65 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS65.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s65"
def statutoryCitation : String := "VwGO § 65 Abs. 3 Satz 1"

/-- Verdict from the two § 65 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (joinderPara2InQuestion : Bool) (personsToJoin : Int) : StatutoryVerdict :=
  if joinderPara2InQuestion then
    (if personsToJoin > 50 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 51 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 50 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 51 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS65.Export
