import NormVM.DeonticCore

-- Public verified interface for the VwGO § 70 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS70.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s70"
def statutoryCitation : String := "VwGO § 70 Abs. 1"

/-- Verdict from the four § 70 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (widerspruchErhoben innerhalbEinesMonats zulaessigeForm
    beiZustaendigerBehoerde : Bool) : StatutoryVerdict :=
  if widerspruchErhoben then
    (if innerhalbEinesMonats && zulaessigeForm && beiZustaendigerBehoerde
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS70.Export
