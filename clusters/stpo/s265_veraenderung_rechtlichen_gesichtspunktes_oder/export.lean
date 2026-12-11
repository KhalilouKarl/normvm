import NormVM.DeonticCore

-- Public verified interface for the StPO § 265 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS265.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s265_veraenderung_rechtlichen_gesichtspunktes_oder"
def statutoryCitation : String := "StPO § 265 Abs. 1"

/-- Verdict from the three § 265 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (differentStatute priorNotice defenseOpportunity : Bool) : StatutoryVerdict :=
  if differentStatute then
    (if priorNotice && defenseOpportunity
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.StpoS265.Export
