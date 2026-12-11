import NormVM.DeonticCore

-- Public verified interface for the ZPO § 110 Abs. 1 and Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS110.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s110_prozesskostensicherheit"
def statutoryCitation : String := "ZPO § 110 Abs. 1, Abs. 2"

/-- Verdict from the three § 110 elements, in the same order as core.lean. -/
def evalVerdict (demandByDefendant residenceOutsideEuEwr exemptionAbs2Applies : Bool) :
    StatutoryVerdict :=
  if demandByDefendant then
    (if residenceOutsideEuEwr && !exemptionAbs2Applies
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS110.Export
