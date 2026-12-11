import NormVM.DeonticCore

-- Public verified interface for the GVG § 198 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GvgS198.Export

open NormVM.DeonticCore

def clusterId : String := "gvg_s198"
def statutoryCitation : String := "GVG § 198 Abs. 1"

/-- Verdict from the four § 198 Abs. 1 conditions, in the same order as core.lean. -/
def evalVerdict (courtProceeding procedureParticipant unreasonableDuration disadvantageFromDuration : Bool) :
    StatutoryVerdict :=
  if courtProceeding then
    (if procedureParticipant && unreasonableDuration && disadvantageFromDuration
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GvgS198.Export
