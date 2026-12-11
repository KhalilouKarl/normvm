import NormVM.DeonticCore

-- Public verified interface for the ZPO § 850b Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS850b.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s850b_bedingt_pfaendbare_bezuege"
def statutoryCitation : String := "ZPO § 850b Abs. 2"

/-- Verdict from the three § 850b Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (incomeListedAbs1 otherMovablesInsufficient pfaendungBillig : Bool) :
    StatutoryVerdict :=
  if incomeListedAbs1 then
    (if otherMovablesInsufficient && pfaendungBillig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS850b.Export
