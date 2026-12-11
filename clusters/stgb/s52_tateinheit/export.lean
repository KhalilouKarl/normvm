import NormVM.DeonticCore

-- Public verified interface for the StGB § 52 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS52.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s52_tateinheit"
def statutoryCitation : String := "StGB § 52 Abs. 4"

/-- Verdict from the three § 52 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (ancillarySanction prescribedByApplicableLaw permittedByApplicableLaw : Bool) :
    StatutoryVerdict :=
  if ancillarySanction then
    (if prescribedByApplicableLaw || permittedByApplicableLaw
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS52.Export
