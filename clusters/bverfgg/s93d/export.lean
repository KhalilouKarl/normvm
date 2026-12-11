import NormVM.DeonticCore

-- Public verified interface for the BVerfGG § 93d Abs. 3 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BverfggS93d.Export

open NormVM.DeonticCore

def clusterId : String := "bverfgg_s93d"
def statutoryCitation : String := "BVerfGG § 93d Abs. 3 Satz 2"

/-- Verdict from the trigger and the consenting-judge count, in the same order as the manifest elements. -/
def evalVerdict (senateAcceptance : Bool) (consentingJudges : Int) : StatutoryVerdict :=
  if senateAcceptance then
    (if 3 ≤ consentingJudges then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 3 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 2 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 3 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BverfggS93d.Export
