import NormVM.DeonticCore

-- Public verified interface for the VwGO § 123 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS123.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s123"
def statutoryCitation : String := "VwGO § 123 Abs. 1 Satz 1"

/-- Verdict from the four elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (applicationFiled rightOfApplicant threatOfFrustration subjectMatterOfDispute : Bool) :
    StatutoryVerdict :=
  if applicationFiled then
    (if rightOfApplicant && threatOfFrustration && subjectMatterOfDispute
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS123.Export
