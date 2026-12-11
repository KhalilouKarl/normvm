import NormVM.DeonticCore

-- Public verified interface for the FGO § 76 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS76.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s76"
def statutoryCitation : String := "FGO § 76 Abs. 3 Satz 1"

/-- Verdict from the three § 76 Abs. 3 elements, in the same order as the manifest. -/
def evalVerdict (lateSubmission deadlineSet proceedingEinspruchOrFg : Bool) : StatutoryVerdict :=
  if lateSubmission then
    (if deadlineSet && proceedingEinspruchOrFg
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

end NormVM.Clusters.FgoS76.Export
