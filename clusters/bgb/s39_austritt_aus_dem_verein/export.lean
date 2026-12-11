import NormVM.DeonticCore

-- Public verified interface for the BGB § 39 Abs. 2 (Halbsatz 2) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS39.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s39_austritt_aus_dem_verein"
def statutoryCitation : String := "BGB § 39 Abs. 2 (Halbsatz 2)"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (kuendigungsfristBestimmt : Bool) (fristMonate : Int) :
    StatutoryVerdict :=
  if kuendigungsfristBestimmt then
    (if decide (fristMonate ≤ 24) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 24 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 25 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 24 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS39.Export
