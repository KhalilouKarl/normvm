import NormVM.DeonticCore

-- Public verified interface for the BGB § 312g Abs. 1, Abs. 2 Satz 1, Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS312g.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s312g_widerrufsrecht"
def statutoryCitation : String := "BGB § 312g Abs. 1, Abs. 2 Satz 1, Abs. 3"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (verbraucher : Bool) (ausserhalbGeschaeftsraeumen : Bool) (fernabsatz : Bool) (ausschlussAbs2 : Bool) (ausschlussAbs3 : Bool) :
    StatutoryVerdict :=
  if verbraucher then
    (if ((ausserhalbGeschaeftsraeumen || fernabsatz) && !(ausschlussAbs2) && !(ausschlussAbs3)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS312g.Export
