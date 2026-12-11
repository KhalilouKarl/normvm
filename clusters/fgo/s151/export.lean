import NormVM.DeonticCore

-- Public verified interface for the FGO § 151 Abs. 2 enforcement-title cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS151.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s151"
def statutoryCitation : String := "FGO § 151 Abs. 2"

/-- Verdict from the four elements, in the same order as the manifest elements. -/
def evalVerdict (enforcementProceeds titleCourtDecision titleInterimOrder titleCostAssessment : Bool) :
    StatutoryVerdict :=
  if enforcementProceeds then
    (if titleCourtDecision || titleInterimOrder || titleCostAssessment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FgoS151.Export
