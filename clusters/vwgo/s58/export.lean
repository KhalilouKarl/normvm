import NormVM.DeonticCore

-- Public verified interface for the VwGO § 58 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS58.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s58"
def statutoryCitation : String := "VwGO § 58 Abs. 1"

/-- Verdict from the three § 58 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (remedyTimeLimitAtIssue instructedInWritingOrElectronically
    instructionStatesRemedySeatAndDeadline : Bool) : StatutoryVerdict :=
  if remedyTimeLimitAtIssue then
    (if instructedInWritingOrElectronically && instructionStatesRemedySeatAndDeadline
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS58.Export
