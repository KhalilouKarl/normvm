import NormVM.DeonticCore

-- Public verified interface for the FamFG § 147 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS147.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s147_erweiterte_aufhebung"
def statutoryCitation : String := "FamFG § 147 Satz 1"

/-- Verdict from the three § 147 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (rechtsbeschwerdeTeilweiseAufgehoben antragEinesBeteiligten zusammenhangGeboten : Bool) :
    StatutoryVerdict :=
  if rechtsbeschwerdeTeilweiseAufgehoben then
    (if antragEinesBeteiligten && zusammenhangGeboten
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

end NormVM.Clusters.FamfgS147.Export
