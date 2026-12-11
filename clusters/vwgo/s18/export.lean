import NormVM.DeonticCore

-- Public verified interface for the VwGO § 18 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS18.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s18"
def statutoryCitation : String := "VwGO § 18"

/-- Verdict from the five § 18 elements, in the same order as core.lean. -/
def evalVerdict (appointmentConsidered temporaryNeed civilServantForLife judicialQualification
    termWithinBounds : Bool) : StatutoryVerdict :=
  if appointmentConsidered then
    (if temporaryNeed && civilServantForLife && judicialQualification && termWithinBounds
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS18.Export
