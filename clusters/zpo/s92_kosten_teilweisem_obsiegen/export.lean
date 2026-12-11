import NormVM.DeonticCore

-- Public verified interface for the ZPO § 92 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS92.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s92_kosten_teilweisem_obsiegen"
def statutoryCitation : String := "ZPO § 92 Abs. 1 Satz 1"

/-- Verdict from the two § 92 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (eachPartyPartlyWins eachPartyPartlyLoses : Bool) : StatutoryVerdict :=
  if eachPartyPartlyWins then
    (if eachPartyPartlyLoses then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS92.Export
