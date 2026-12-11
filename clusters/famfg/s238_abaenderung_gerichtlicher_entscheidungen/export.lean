import NormVM.DeonticCore

-- Public verified interface for the FamFG § 238 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS238.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s238_abaenderung_gerichtlicher_entscheidungen"
def statutoryCitation : String := "FamFG § 238 Abs. 1"

/-- Verdict from the three § 238 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (finalDecisionInMainProceedings recurringFutureObligation
    substantialChangeAlleged : Bool) : StatutoryVerdict :=
  if finalDecisionInMainProceedings then
    (if recurringFutureObligation && substantialChangeAlleged
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS238.Export
