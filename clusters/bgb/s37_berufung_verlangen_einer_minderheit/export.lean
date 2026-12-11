import NormVM.DeonticCore

-- Public verified interface for the BGB § 37 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS37.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s37_berufung_verlangen_einer_minderheit"
def statutoryCitation : String := "BGB § 37 Abs. 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (verlangenGestellt : Bool) (satzungTeilBestimmt : Bool) (satzungTeilBps : Int) (verlangendeBps : Int) (schriftlich : Bool) (zweckGruende : Bool) :
    StatutoryVerdict :=
  if verlangenGestellt then
    (if (((satzungTeilBestimmt && decide (verlangendeBps ≥ satzungTeilBps)) || (!(satzungTeilBestimmt) && decide (verlangendeBps ≥ 1000))) && schriftlich && zweckGruende) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 1000 1000 true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 1001 1000 true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 1000 1000 false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS37.Export
