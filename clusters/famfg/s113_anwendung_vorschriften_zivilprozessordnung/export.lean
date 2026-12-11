import NormVM.DeonticCore

-- Public verified interface for the FamFG § 113 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS113.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s113_anwendung_vorschriften_zivilprozessordnung"
def statutoryCitation : String := "FamFG § 113 Abs. 1 Satz 1"

/-- Verdict from the three § 113 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (ehesache familienstreitsache vorschriftInAbs1Liste : Bool) :
    StatutoryVerdict :=
  if ehesache || familienstreitsache then
    (if (ehesache || familienstreitsache) && vorschriftInAbs1Liste
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS113.Export
