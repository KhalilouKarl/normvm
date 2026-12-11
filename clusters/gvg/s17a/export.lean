import NormVM.DeonticCore

-- Public verified interface for the GVG § 17a Abs. 1 cluster (binding effect of a path-of-law declaration).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GvgS17a.Export

open NormVM.DeonticCore

def clusterId : String := "gvg_s17a"
def statutoryCitation : String := "GVG § 17a Abs. 1"

/-- Verdict from the three § 17a Abs. 1 elements, in the same order as the manifest elements. -/
def evalVerdict (zulaessig_erklaert rechtskraeftig anderes_gericht : Bool) : StatutoryVerdict :=
  if zulaessig_erklaert then
    (if rechtskraeftig && anderes_gericht then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.GvgS17a.Export
