import NormVM.DeonticCore

-- Public verified interface for the ZPO § 817a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS817a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s817a_mindestgebot"
def statutoryCitation : String := "ZPO § 817a Abs. 1 Satz 1"

/-- Verdict from the three § 817a Abs. 1 elements, in the same order as core.lean.
    Amounts in euro cents. -/
def evalVerdict (bidPlaced : Bool) (bidCents marketValueCents : Int) : StatutoryVerdict :=
  if bidPlaced then
    (if 2 * bidCents ≥ marketValueCents then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 60000 100000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 10000 100000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS817a.Export
