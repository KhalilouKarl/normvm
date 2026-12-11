import NormVM.DeonticCore

-- Public verified interface for the BVFG § 4 Abs. 1 (Spätaussiedler) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BvfgS4.Export

open NormVM.DeonticCore

def clusterId : String := "bvfg_s4_spaetaussiedler"
def statutoryCitation : String := "BVFG § 4 Abs. 1"

/-- Verdict from the four § 4 Abs. 1 conditions, in the same order as core.lean. -/
def evalVerdict (ussrExitAufnahme settledWithinSixMonths stichtagCriterion wohnsitzAussiedlungsgebiete : Bool) :
    StatutoryVerdict :=
  if ussrExitAufnahme then
    (if settledWithinSixMonths && stichtagCriterion && wohnsitzAussiedlungsgebiete
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BvfgS4.Export
