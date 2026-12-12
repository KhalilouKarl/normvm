import NormVM.DeonticCore

-- Public verified interface for the UStG § 19 Abs. 1 Satz 1, Abs. 3 Satz 1, Abs. 6 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Ustg1980S19.Export

open NormVM.DeonticCore

def clusterId : String := "ustg_1980_s19_besteuerung_kleinunternehmer"
def statutoryCitation : String := "UStG § 19 Abs. 1 Satz 1, Abs. 3 Satz 1, Abs. 6 Satz 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (ansaessig : Bool) (vorjahrCents : Int) (laufendCents : Int) (neueFahrzeuge : Bool) (verzichtAbs3 : Bool) :
    StatutoryVerdict :=
  if ansaessig then
    (if (decide (vorjahrCents ≤ 2500000) && decide (laufendCents ≤ 10000000) && !(neueFahrzeuge) && !(verzichtAbs3)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 2500000 2500000 false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 2500001 2500000 false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 2500000 2500000 false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Ustg1980S19.Export
