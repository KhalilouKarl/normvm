import NormVM.DeonticCore

-- Public verified interface for the EStG § 50j Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS50j.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s50j_versagung_entlastung_kapitalertragsteuern_bestimmten"
def statutoryCitation : String := "EStG § 50j Abs. 1 Satz 1"

/-- Verdict from the four § 50j Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (treatyBelowDomesticRate continuousBeneficialOwner continuousMinValueRisk
    notObligedToPassOn : Bool) : StatutoryVerdict :=
  if treatyBelowDomesticRate then
    (if continuousBeneficialOwner && continuousMinValueRisk && notObligedToPassOn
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

end NormVM.Clusters.EstgS50j.Export
