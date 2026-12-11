import NormVM.DeonticCore

-- Public verified interface for the VwGO § 42 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS42.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s42"
def statutoryCitation : String := "VwGO § 42 Abs. 2"

/-- Verdict from the three § 42 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (concernsAdministrativeAct otherStatutoryRuleApplies assertsRightsViolation : Bool) :
    StatutoryVerdict :=
  if concernsAdministrativeAct then
    (if otherStatutoryRuleApplies || assertsRightsViolation
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS42.Export
