import NormVM.DeonticCore

-- Public verified interface for the AktG § 132 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS132.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s132_gerichtliche_entscheidung_ueber_auskunftsrecht"
def statutoryCitation : String := "AktG § 132 Abs. 2"

/-- Verdict from the five § 132 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (antragGestellt auskunftNichtGegeben beschlussZumTagesordnungspunkt
    widerspruchErklaert antragBinnenZweiWochen : Bool) : StatutoryVerdict :=
  if antragGestellt then
    (if (auskunftNichtGegeben || (beschlussZumTagesordnungspunkt && widerspruchErklaert))
        && antragBinnenZweiWochen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS132.Export
