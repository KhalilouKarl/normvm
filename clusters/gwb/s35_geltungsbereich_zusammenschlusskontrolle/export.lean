import NormVM.DeonticCore

-- Public verified interface for the GWB § 35 Abs. 1, Abs. 2, Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GwbS35.Export

open NormVM.DeonticCore

def clusterId : String := "gwb_s35_geltungsbereich_zusammenschlusskontrolle"
def statutoryCitation : String := "GWB § 35 Abs. 1, Abs. 2, Abs. 3"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (zusammenschluss : Bool) (umsatzWeltweitCent : Int) (umsatzInlandEinesCent : Int) (umsatzInlandAnderesCent : Int) (kommunaleGebietsreform : Bool) (verbundgruppeAusnahme : Bool) (euKommissionAusschliesslich : Bool) :
    StatutoryVerdict :=
  if zusammenschluss then
    (if (decide (umsatzWeltweitCent > 50000000000) && decide (umsatzInlandEinesCent > 5000000000) && decide (umsatzInlandAnderesCent > 1750000000) && !(kommunaleGebietsreform) && !(verbundgruppeAusnahme) && !(euKommissionAusschliesslich)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 50000000001 50000000000 5000000000 false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 0 50000000000 5000000000 false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 50000000001 50000000000 5000000000 false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GwbS35.Export
