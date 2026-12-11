import NormVM.DeonticCore

-- Public verified interface for the ZPO § 888 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS888.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s888_nicht_vertretbare_handlungen"
def statutoryCitation : String := "ZPO § 888"

/-- Verdict from the three § 888 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (actNotByThirdParty dependsSolelyOnDebtorWill onApplication : Bool) :
    StatutoryVerdict :=
  if actNotByThirdParty then
    (if dependsSolelyOnDebtorWill && onApplication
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

end NormVM.Clusters.ZpoS888.Export
