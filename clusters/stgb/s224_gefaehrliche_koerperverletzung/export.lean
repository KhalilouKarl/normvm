import NormVM.DeonticCore

-- Public verified interface for the StGB § 224 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS224.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s224_gefaehrliche_koerperverletzung"
def statutoryCitation : String := "StGB § 224 Abs. 1"

/-- Verdict from the six elements, in the same order as the manifest elements. -/
def evalVerdict (koerperverletzung_begangen mittel_gift mittel_waffe mittel_hinterlist
    gemeinschaftlich mittel_lebensgefaehrdend : Bool) : StatutoryVerdict :=
  if koerperverletzung_begangen then
    (if mittel_gift || mittel_waffe || mittel_hinterlist || gemeinschaftlich || mittel_lebensgefaehrdend
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS224.Export
