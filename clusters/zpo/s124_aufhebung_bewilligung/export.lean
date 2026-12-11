import NormVM.DeonticCore

-- Public verified interface for the ZPO § 124 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS124.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s124_aufhebung_bewilligung"
def statutoryCitation : String := "ZPO § 124 Abs. 2"

/-- Verdict from the three § 124 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (evidence_requested_by_party based_on_unconsidered_circumstances
    no_prospect_or_frivolous : Bool) : StatutoryVerdict :=
  if evidence_requested_by_party then
    (if based_on_unconsidered_circumstances && no_prospect_or_frivolous
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS124.Export
