import NormVM.DeonticCore

-- Public verified interface for the FamFG § 17 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS17.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s17"
def statutoryCitation : String := "FamFG § 17 Abs. 1"

/-- Verdict from the three FamFG § 17 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (fristVerhindert ohneVerschulden aufAntrag : Bool) : StatutoryVerdict :=
  if fristVerhindert then
    (if ohneVerschulden && aufAntrag then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS17.Export
