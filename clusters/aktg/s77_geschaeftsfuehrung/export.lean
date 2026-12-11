import NormVM.DeonticCore

-- Public verified interface for the AktG § 77 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS77.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s77_geschaeftsfuehrung"
def statutoryCitation : String := "AktG § 77 Abs. 2"

/-- Verdict from the three § 77 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (resolutionOnRules resolutionUnanimous rulesCompetenceWithdrawn : Bool) :
    StatutoryVerdict :=
  if resolutionOnRules then
    (if resolutionUnanimous && !rulesCompetenceWithdrawn
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS77.Export
