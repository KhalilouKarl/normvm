import NormVM.DeonticCore

-- Public verified interface for the InsO § 134 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.InsoS134.Export

open NormVM.DeonticCore

def clusterId : String := "inso_s134_unentgeltliche_leistung"
def statutoryCitation : String := "InsO § 134 Abs. 1"

/-- Verdict from the three § 134 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (leistungDesSchuldners unentgeltlich innerhalbVierJahreVorAntrag : Bool) :
    StatutoryVerdict :=
  if leistungDesSchuldners then
    (if unentgeltlich && innerhalbVierJahreVorAntrag
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.InsoS134.Export
