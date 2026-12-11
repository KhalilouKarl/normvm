import NormVM.DeonticCore

-- Public verified interface for the KSchG § 4 Satz 1 cluster (Klageerhebung).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KschgS4.Export

open NormVM.DeonticCore

def clusterId : String := "kschg_s4_anrufung_arbeitsgerichts"
def statutoryCitation : String := "KSchG § 4 Satz 1"

/-- Verdict from the four § 4 Satz 1 elements, in the same order as the manifest elements. -/
def evalVerdict (geltendGemacht schriftlicheKuendigungZugegangen klageBeimArbeitsgericht
    klageInnerhalbDreiWochen : Bool) : StatutoryVerdict :=
  if geltendGemacht then
    (if schriftlicheKuendigungZugegangen && klageBeimArbeitsgericht && klageInnerhalbDreiWochen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.KschgS4.Export
