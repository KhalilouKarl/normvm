import NormVM.DeonticCore

-- Public verified interface for the StGB § 57 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StgbS57.Export

open NormVM.DeonticCore

def clusterId : String := "stgb_s57_aussetzung_strafrestes_zeitiger_freiheitsstrafe"
def statutoryCitation : String := "StGB § 57 Abs. 1"

/-- Verdict from the five Abs. 1 conditions, in the same order as the manifest elements. -/
def evalVerdict (zeitigeFreiheitsstrafe zweiDrittelVerbuesst mindestensZweiMonateVerbuesst
    sicherheitsinteresseVertretbar einwilligung : Bool) : StatutoryVerdict :=
  if zeitigeFreiheitsstrafe then
    (if zweiDrittelVerbuesst && mindestensZweiMonateVerbuesst
        && sicherheitsinteresseVertretbar && einwilligung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StgbS57.Export
