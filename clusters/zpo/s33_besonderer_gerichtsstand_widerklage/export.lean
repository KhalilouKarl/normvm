import NormVM.DeonticCore

-- Public verified interface for the ZPO § 33 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS33.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s33_besonderer_gerichtsstand_widerklage"
def statutoryCitation : String := "ZPO § 33 Abs. 1, Abs. 2"

/-- Verdict from the three § 33 elements, in the same order as manifest.json. -/
def evalVerdict (counterclaimInAction counterclaimConnected para40Abs2AgreementInadmissible : Bool) :
    StatutoryVerdict :=
  if counterclaimInAction then
    (if counterclaimConnected && !para40Abs2AgreementInadmissible
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS33.Export
