import NormVM.DeonticCore

-- Public verified interface for the VwGO § 87b Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS87b.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s87b"
def statutoryCitation : String := "VwGO § 87b Abs. 3"

/-- Verdict from the five § 87b Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (lateSubmissionAfterDeadline admissionDelaysProceedings
    delayNotSufficientlyExcused warnedAboutConsequences
    factsEstablishableWithoutCooperation : Bool) : StatutoryVerdict :=
  if lateSubmissionAfterDeadline then
    (if admissionDelaysProceedings && delayNotSufficientlyExcused
        && warnedAboutConsequences && !factsEstablishableWithoutCooperation
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS87b.Export
