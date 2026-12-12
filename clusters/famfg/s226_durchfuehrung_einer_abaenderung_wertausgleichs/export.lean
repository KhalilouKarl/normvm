import NormVM.DeonticCore

-- Public verified interface for the FamFG § 226 Abs. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS226.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s226_durchfuehrung_einer_abaenderung_wertausgleichs"
def statutoryCitation : String := "FamFG § 226 Abs. 5"

/-- Verdict from the three § 226 Abs. 5 elements, in the same order as core.lean. -/
def evalVerdict (applicantSpouseDiedBeforeFinal continuationDemanded demandWithinOneMonth : Bool) :
    StatutoryVerdict :=
  if applicantSpouseDiedBeforeFinal then
    (if continuationDemanded && demandWithinOneMonth
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS226.Export
