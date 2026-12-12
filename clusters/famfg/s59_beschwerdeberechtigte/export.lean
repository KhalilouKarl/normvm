import NormVM.DeonticCore

-- Public verified interface for the FamFG § 59 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS59.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s59_beschwerdeberechtigte"
def statutoryCitation : String := "FamFG § 59 Abs. 2"

/-- Verdict from the three § 59 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (decisionOnlyOnApplication applicationRejected partyIsApplicant : Bool) :
    StatutoryVerdict :=
  if decisionOnlyOnApplication && applicationRejected then
    (if partyIsApplicant then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.FamfgS59.Export
