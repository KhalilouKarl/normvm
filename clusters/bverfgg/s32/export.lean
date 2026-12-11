import NormVM.DeonticCore

-- Public verified interface for the BVerfGG § 32 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BverfggS32.Export

open NormVM.DeonticCore

def clusterId : String := "bverfgg_s32"
def statutoryCitation : String := "BVerfGG § 32 Abs. 1"

/-- Verdict from the three § 32 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (streitfall gefahrenlage dringendGeboten : Bool) : StatutoryVerdict :=
  if streitfall then
    (if gefahrenlage && dringendGeboten then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.BverfggS32.Export
