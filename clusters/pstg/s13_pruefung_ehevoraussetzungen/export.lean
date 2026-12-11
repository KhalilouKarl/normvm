import NormVM.DeonticCore

-- Public verified interface for the PStG § 13 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PstgS13.Export

open NormVM.DeonticCore

def clusterId : String := "pstg_s13_pruefung_ehevoraussetzungen"
def statutoryCitation : String := "PStG § 13 Abs. 3"

/-- Verdict from the three PStG § 13 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (lebensgefaehrlicheErkrankungOhnePruefung aufschubNichtMoeglichNachgewiesen
    keinEhehindernisGlaubhaftGemacht : Bool) : StatutoryVerdict :=
  if lebensgefaehrlicheErkrankungOhnePruefung then
    (if aufschubNichtMoeglichNachgewiesen && keinEhehindernisGlaubhaftGemacht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PstgS13.Export
