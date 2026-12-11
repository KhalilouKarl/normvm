import NormVM.DeonticCore

-- Public verified interface for the ZPO § 58 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS58.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s58"
def statutoryCitation : String := "ZPO § 58 Abs. 1"

/-- Verdict from the four ZPO § 58 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (claimLandRightInSuit landAbandonedByOwner notYetAcquiredByAppropriator
    onApplication : Bool) : StatutoryVerdict :=
  if claimLandRightInSuit then
    (if landAbandonedByOwner && notYetAcquiredByAppropriator && onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS58.Export
