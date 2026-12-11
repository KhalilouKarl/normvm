import NormVM.DeonticCore

-- Public verified interface for the VwGO § 94 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS94.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s94"
def statutoryCitation : String := "VwGO § 94"

/-- Verdict from the three § 94 elements, in the same order as core.lean. -/
def evalVerdict (decisionDependsOnRelation relationInOtherPendingCase
    relationDeterminedByAuthority : Bool) : StatutoryVerdict :=
  if decisionDependsOnRelation then
    (if relationInOtherPendingCase || relationDeterminedByAuthority
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS94.Export
