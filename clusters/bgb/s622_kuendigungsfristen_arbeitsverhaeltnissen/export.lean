import NormVM.DeonticCore

-- Public verified interface for the BGB § 622 Abs. 5 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS622.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s622_kuendigungsfristen_arbeitsverhaeltnissen"
def statutoryCitation : String := "BGB § 622 Abs. 5 Satz 1 und 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (kuerzereFristVereinbart : Bool) (aushilfe : Bool) (fortgesetztUeberDreiMonate : Bool) (arbeitnehmerGewichtetX100 : Int) (fristTage : Int) :
    StatutoryVerdict :=
  if kuerzereFristVereinbart then
    (if ((aushilfe && !(fortgesetztUeberDreiMonate)) || (decide (arbeitnehmerGewichtetX100 ≤ 2000) && decide (fristTage ≥ 28))) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true 28 28 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true 2001 28 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false 28 28 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS622.Export
