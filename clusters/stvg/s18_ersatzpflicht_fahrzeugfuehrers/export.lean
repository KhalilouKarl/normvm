import NormVM.DeonticCore

-- Public verified interface for the StVG § 18 Abs. 1 Ersatzpflicht cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StvgS18.Export

open NormVM.DeonticCore

def clusterId : String := "stvg_s18_ersatzpflicht_fahrzeugfuehrers"
def statutoryCitation : String := "StVG § 18 Abs. 1"

/-- Verdict from the three § 18 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (casePar7Abs1 fuehrerDesKraftfahrzeugs verschuldenDesFuehrers : Bool) :
    StatutoryVerdict :=
  if casePar7Abs1 then
    (if fuehrerDesKraftfahrzeugs && verschuldenDesFuehrers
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

end NormVM.Clusters.StvgS18.Export
