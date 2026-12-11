import NormVM.DeonticCore

-- Public verified interface for the FamFG § 81 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS81.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s81_grundsatz_kostenpflicht"
def statutoryCitation : String := "FamFG § 81 Abs. 4"

/-- Verdict from the three § 81 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (isDritter taetigkeitDurchIhnVeranlasst grobesVerschulden : Bool) :
    StatutoryVerdict :=
  if isDritter then
    (if taetigkeitDurchIhnVeranlasst && grobesVerschulden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS81.Export
