import NormVM.DeonticCore

-- Public verified interface for the FamFG § 109 Abs. 1 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS109.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s109_anerkennungshindernisse"
def statutoryCitation : String := "FamFG § 109 Abs. 1 Nr. 2"

/-- Verdict from the three § 109 Abs. 1 Nr. 2 elements, in the same order as core.lean. -/
def evalVerdict (meritsNotAddressed invokesServiceDefect initiatingDocumentDefective : Bool) :
    StatutoryVerdict :=
  if meritsNotAddressed then
    (if invokesServiceDefect && initiatingDocumentDefective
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

end NormVM.Clusters.FamfgS109.Export
