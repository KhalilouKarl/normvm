import NormVM.DeonticCore

-- Public verified interface for the ZPO § 811a Abs. 1 cluster (Austauschpfändung).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS811a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s811a_austauschpfaendung"
def statutoryCitation : String := "ZPO § 811a Abs. 1"

/-- Verdict from the three § 811a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (seizedItem811Protected creditorReplacementBeforeSeizure
    replacementNotTimelyOrUnzumutbar : Bool) : StatutoryVerdict :=
  if seizedItem811Protected then
    (if creditorReplacementBeforeSeizure || replacementNotTimelyOrUnzumutbar
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS811a.Export
