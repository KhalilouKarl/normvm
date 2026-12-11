import NormVM.DeonticCore

-- Public verified interface for the StBerG § 7 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS7.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s7_untersagung_hilfeleistung_steuersachen_verordnungsermaechtigung"
def statutoryCitation : String := "StBerG § 7 Abs. 3"

/-- Verdict from the three § 7 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (geschaeftsmaessigeHilfeInSteuersachen unentgeltlich an_angehoerige_15_ao : Bool) :
    StatutoryVerdict :=
  if geschaeftsmaessigeHilfeInSteuersachen then
    (if unentgeltlich && an_angehoerige_15_ao then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS7.Export
