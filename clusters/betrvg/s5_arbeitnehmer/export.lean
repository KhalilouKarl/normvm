import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 5 Abs. 3 Satz 2 cluster (leitender Angestellter).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS5.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s5_arbeitnehmer"
def statutoryCitation : String := "BetrVG § 5 Abs. 3 Satz 2"

/-- Verdict from the five elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (stellungNachVertrag einstellungEntlassung generalvollmachtOderProkura
    regelmaessigeAufgaben entscheidungFrei : Bool) : StatutoryVerdict :=
  if stellungNachVertrag then
    (if einstellungEntlassung || generalvollmachtOderProkura || (regelmaessigeAufgaben && entscheidungFrei)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS5.Export
