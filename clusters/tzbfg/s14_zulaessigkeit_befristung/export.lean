import NormVM.DeonticCore

-- Public verified interface for the TzBfG § 14 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TzbfgS14.Export

open NormVM.DeonticCore

def clusterId : String := "tzbfg_s14_zulaessigkeit_befristung"
def statutoryCitation : String := "TzBfG § 14 Abs. 1"

/-- Verdict from the five elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (befristungArbeitsvertrag grundVoruebergehenderBedarf grundVertretung
    grundErprobung weitererSachlicherGrund : Bool) : StatutoryVerdict :=
  if befristungArbeitsvertrag then
    (if grundVoruebergehenderBedarf || grundVertretung || grundErprobung || weitererSachlicherGrund
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TzbfgS14.Export
