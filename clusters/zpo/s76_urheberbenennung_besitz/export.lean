import NormVM.DeonticCore

-- Public verified interface for the ZPO § 76 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS76.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s76_urheberbenennung_besitz"
def statutoryCitation : String := "ZPO § 76 Abs. 1"

/-- Verdict from the four § 76 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (suedAsPossessor possessionClaimedUnder868 indirectPossessorNamedWithNotice
    beforeMainHearing : Bool) : StatutoryVerdict :=
  if suedAsPossessor then
    (if possessionClaimedUnder868 && indirectPossessorNamedWithNotice && beforeMainHearing
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS76.Export
