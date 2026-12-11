import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 87 Abs. 3 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS87.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s87_grundsatz"
def statutoryCitation : String := "ArbGG § 87 Abs. 3 Satz 2"

/-- Verdict from the three elements of § 87 Abs. 3 Satz 2, in the same order as core.lean. -/
def evalVerdict (newSubmissionMissedDeadline delaysProceedings notExcused : Bool) :
    StatutoryVerdict :=
  if newSubmissionMissedDeadline then
    (if delaysProceedings && notExcused
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS87.Export
