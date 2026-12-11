import NormVM.DeonticCore

-- Public verified interface for the BGB § 52 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS52.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s52_sicherung_glaeubiger"
def statutoryCitation : String := "BGB § 52 Abs. 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (nichtAusfuehrbar : Bool) (streitig : Bool) (sicherheitGeleistet : Bool) :
    StatutoryVerdict :=
  if (nichtAusfuehrbar || streitig) then
    (if sicherheitGeleistet then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS52.Export
