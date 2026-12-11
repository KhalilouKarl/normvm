import NormVM.DeonticCore

-- Public verified interface for the VwGO § 67a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS67a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s67a"
def statutoryCitation : String := "VwGO § 67a Abs. 1 Satz 1"

/-- Verdict from the three § 67a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (moreThanTwentyInSameInterest notRepresentedByCounsel properConductImpaired : Bool) :
    StatutoryVerdict :=
  if moreThanTwentyInSameInterest then
    (if notRepresentedByCounsel && properConductImpaired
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

end NormVM.Clusters.VwgoS67a.Export
