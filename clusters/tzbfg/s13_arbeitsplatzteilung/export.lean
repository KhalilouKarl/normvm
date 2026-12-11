import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 13 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS13.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s13_arbeitsplatzteilung"
def statutoryCitation : String := "TzBfG § 13 Abs. 1"

/-- Verdict from the three TzBfG § 13 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (arbeitsplatzteilungVereinbart arbeitnehmerVerhindert vertretungsgrundlageGegeben : Bool) :
    StatutoryVerdict :=
  if arbeitsplatzteilungVereinbart then
    (if arbeitnehmerVerhindert && vertretungsgrundlageGegeben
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

end NormVM.Clusters.TzbfgS13.Export
