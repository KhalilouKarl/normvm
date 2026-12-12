import NormVM.DeonticCore

-- Public verified interface for the FamFG § 142 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS142.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s142_einheitliche_endentscheidung_abweisung_scheidungsantrags"
def statutoryCitation : String := "FamFG § 142 Abs. 2"

/-- Verdict from the three § 142 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (divorcePetitionDismissed folgesache137Abs3 continuationDeclared : Bool) :
    StatutoryVerdict :=
  if divorcePetitionDismissed then
    (if !folgesache137Abs3 && !continuationDeclared
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS142.Export
