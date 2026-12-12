import NormVM.DeonticCore

-- Public verified interface for the StVG § 7 Abs. 1 bis 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StvgS7.Export

open NormVM.DeonticCore

def clusterId : String := "stvg_s7_haftung_halters_schwarzfahrt"
def statutoryCitation : String := "StVG § 7 Abs. 1 bis 3"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (betriebKfz : Bool) (menschGetoetet : Bool) (koerperGesundheitVerletzt : Bool) (sacheBeschaedigt : Bool) (istHalter : Bool) (hoehereGewalt : Bool) (schwarzfahrt : Bool) (ermoeglichtDurchVerschulden : Bool) :
    StatutoryVerdict :=
  if (betriebKfz && (menschGetoetet || koerperGesundheitVerletzt || sacheBeschaedigt) && istHalter) then
    (if (!(hoehereGewalt) && (!(schwarzfahrt) || ermoeglichtDurchVerschulden)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StvgS7.Export
