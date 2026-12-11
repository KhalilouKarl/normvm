import NormVM.DeonticCore

-- Public verified interface for the FamFG § 89 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS89.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s89_ordnungsmittel"
def statutoryCitation : String := "FamFG § 89 Abs. 1"

/-- Verdict from the three § 89 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (zuwiderhandlungTitel ordnungsgeldNichtBeitreibbar ordnungsgeldOhneErfolg : Bool) :
    StatutoryVerdict :=
  if zuwiderhandlungTitel then
    (if ordnungsgeldNichtBeitreibbar || ordnungsgeldOhneErfolg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS89.Export
