import NormVM.DeonticCore

-- Public verified interface for the BGB § 622 Abs. 1 Kündigungsfrist cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS622Kuendigungsfristen.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s622_kuendigungsfristen"
def statutoryCitation : String := "BGB § 622 Abs. 1"

/-- Verdict from the three § 622 Abs. 1 inputs, in the same order as core.lean. -/
def evalVerdict (employmentRelationship : Bool) (noticeDays : Int) (endsOn15thOrMonthEnd : Bool) :
    StatutoryVerdict :=
  if employmentRelationship then
    (if noticeDays = 28 ∧ endsOn15thOrMonthEnd = true
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 28 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 14 true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 14 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS622Kuendigungsfristen.Export
