import NormVM.DeonticCore

-- Public verified interface for the ZPO § 94 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS94.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s94_kosten_uebergegangenem_anspruch"
def statutoryCitation : String := "ZPO § 94"

/-- Verdict from the three § 94 elements, in the same order as core.lean. -/
def evalVerdict (plaintiffAssertsTransferredClaim noticeOrProofOmitted defendantInducedToContest : Bool) :
    StatutoryVerdict :=
  if plaintiffAssertsTransferredClaim then
    (if noticeOrProofOmitted && defendantInducedToContest
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS94.Export
