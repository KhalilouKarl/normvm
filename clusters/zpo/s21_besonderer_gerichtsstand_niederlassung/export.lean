import NormVM.DeonticCore

-- Public verified interface for the ZPO § 21 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS21.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s21_besonderer_gerichtsstand_niederlassung"
def statutoryCitation : String := "ZPO § 21 Abs. 1"

/-- Verdict from the three § 21 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (operatesTradeEnterprise directContractBranch claimRelatesToBranchBusiness : Bool) :
    StatutoryVerdict :=
  if operatesTradeEnterprise then
    (if directContractBranch && claimRelatesToBranchBusiness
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

end NormVM.Clusters.ZpoS21.Export
