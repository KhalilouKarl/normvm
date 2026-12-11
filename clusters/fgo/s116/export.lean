import NormVM.DeonticCore

-- Public verified interface for the FGO § 116 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS116.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s116"
def statutoryCitation : String := "FGO § 116 Abs. 3"

/-- Verdict from the four conditions, in the same order as core.lean. -/
def evalVerdict (beschwerdeEingelegt begruendungFrist begruendungBeiBfh darlegungVoraussetzungen : Bool) :
    StatutoryVerdict :=
  if beschwerdeEingelegt then
    (if begruendungFrist && begruendungBeiBfh && darlegungVoraussetzungen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FgoS116.Export
