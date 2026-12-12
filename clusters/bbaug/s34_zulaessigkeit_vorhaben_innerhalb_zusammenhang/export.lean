import NormVM.DeonticCore

-- Public verified interface for the BauGB § 34 Abs. 1 Satz 1 und 2, Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BbaugS34.Export

open NormVM.DeonticCore

def clusterId : String := "bbaug_s34_zulaessigkeit_vorhaben_innerhalb_zusammenhang"
def statutoryCitation : String := "BauGB § 34 Abs. 1 Satz 1 und 2, Abs. 3"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (imZusammenhangBebautenOrtsteil : Bool) (fuegtSichEin : Bool) (erschliessungGesichert : Bool) (wohnArbeitsverhaeltnisseGewahrt : Bool) (ortsbildBeeintraechtigt : Bool) (schaedlicheAuswirkungenZvb : Bool) :
    StatutoryVerdict :=
  if imZusammenhangBebautenOrtsteil then
    (if (fuegtSichEin && erschliessungGesichert && wohnArbeitsverhaeltnisseGewahrt && !(ortsbildBeeintraechtigt) && !(schaedlicheAuswirkungenZvb)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BbaugS34.Export
