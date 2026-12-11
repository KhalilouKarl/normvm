import NormVM.DeonticCore

-- Public verified interface for the EStG § 36a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS36a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s36a_beschraenkung_anrechenbarkeit_kapitalertragsteuer"
def statutoryCitation : String := "EStG § 36a Abs. 1 Satz 1"

/-- Verdict from the four § 36a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (capitalIncome1a economicOwnerHoldingPeriod minimumValueRiskBorne
    notObligedToPassOn : Bool) : StatutoryVerdict :=
  if capitalIncome1a then
    (if economicOwnerHoldingPeriod && minimumValueRiskBorne && notObligedToPassOn
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS36a.Export
