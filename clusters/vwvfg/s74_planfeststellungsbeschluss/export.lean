import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 74 Absatz 1 Satz 2 und 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS74.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s74_planfeststellungsbeschluss"
def statutoryCitation : String := "VwVfG § 74 Absatz 1 Satz 2 und 3"

/-- Verdict from the three § 74 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (verlangenDesTraegers stichtagMehrAlsZwoelfMonate planungNach73cGeaendert : Bool) :
    StatutoryVerdict :=
  if verlangenDesTraegers then
    (if (!stichtagMehrAlsZwoelfMonate) && (!planungNach73cGeaendert)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS74.Export
