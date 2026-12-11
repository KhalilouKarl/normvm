import NormVM.DeonticCore

-- Public verified interface for the FamFG § 60 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS60.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s60_beschwerderecht_minderjaehriger"
def statutoryCitation : String := "FamFG § 60"

/-- Verdict from the four § 60 elements, in the same order as core.lean. -/
def evalVerdict (minorOrWard matterInScope geschaeftsunfaehig completed14Years : Bool) :
    StatutoryVerdict :=
  if minorOrWard then
    (if matterInScope && !geschaeftsunfaehig && completed14Years
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS60.Export
