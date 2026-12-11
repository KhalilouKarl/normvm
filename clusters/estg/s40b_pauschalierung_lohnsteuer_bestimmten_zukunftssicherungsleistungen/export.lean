import NormVM.DeonticCore

-- Public verified interface for the EStG § 40b Abs. 1 and Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS40b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s40b"
def statutoryCitation : String := "EStG § 40b Abs. 1, Abs. 2 Satz 1"

/-- Verdict from the three § 40b elements, in the same order as manifest.tatbestand.elements.
    Amounts are in EUR cents; 175200 cents is 1 752 Euro. -/
def evalVerdict (pensionskasseZuwendung : Bool) (zuwendungenKalenderjahrCents : Int)
    (erstesDienstverhaeltnis : Bool) : StatutoryVerdict :=
  if pensionskasseZuwendung then
    (if decide (zuwendungenKalenderjahrCents ≤ 175200) && erstesDienstverhaeltnis
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 100000 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 175201 true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS40b.Export
