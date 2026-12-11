import NormVM.DeonticCore

-- Public verified interface for the ZPO § 709 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS709.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s709_vorlaeufige_vollstreckbarkeit_gegen_sicherheitsleistung"
def statutoryCitation : String := "ZPO § 709 Satz 1"

/-- Verdict from the two § 709 Satz 1 elements, in the same order as core.lean.
    Silent when the trigger is false; Negated when the judgment is listed in § 708;
    otherwise Holds. -/
def evalVerdict (judgmentRequiresRuling listedInS708 : Bool) : StatutoryVerdict :=
  if judgmentRequiresRuling then
    (if listedInS708 then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS709.Export
