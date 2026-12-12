import NormVM.DeonticCore

-- Public verified interface for the ZPO § 269 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS269.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s269_klageruecknahme"
def statutoryCitation : String := "ZPO § 269 Abs. 3 Satz 2"

/-- Verdict from the three § 269 Abs. 3 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (claimWithdrawn costsAlreadyFinal costsImposedOnDefendantOtherGround : Bool) :
    StatutoryVerdict :=
  if claimWithdrawn then
    (if !costsAlreadyFinal && !costsImposedOnDefendantOtherGround
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS269.Export
