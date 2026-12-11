import NormVM.DeonticCore

-- Public verified interface for the ZPO § 850f Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS850f.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s850f_anderung_unpfaendbaren_betrages"
def statutoryCitation : String := "ZPO § 850f Abs. 1"

/-- Verdict from the five § 850f Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (schuldnerAntrag lebensunterhaltNichtGedeckt besondereBeduerfnisse
    unterhaltspflichtenUmfang glaeubigerBelangeNichtEntgegen : Bool) : StatutoryVerdict :=
  if schuldnerAntrag then
    (if (lebensunterhaltNichtGedeckt || besondereBeduerfnisse || unterhaltspflichtenUmfang)
        && glaeubigerBelangeNichtEntgegen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS850f.Export
