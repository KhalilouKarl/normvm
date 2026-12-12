import NormVM.DeonticCore

-- Public verified interface for the ZPO § 799a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS799a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s799a"
def statutoryCitation : String := "ZPO § 799a Abs. 1 Satz 1"

/-- Verdict from the three § 799a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (otherCreditorEnforces ownerSubmissionInDeed enforcementDeclaredInadmissible : Bool) :
    StatutoryVerdict :=
  if otherCreditorEnforces then
    (if ownerSubmissionInDeed && enforcementDeclaredInadmissible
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

end NormVM.Clusters.ZpoS799a.Export
