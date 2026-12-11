import NormVM.DeonticCore

-- Public verified interface for the EStG § 6c Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS6c.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s6c_ubertragung_stiller_reserven_veraeusserung"
def statutoryCitation : String := "EStG § 6c Abs. 2 Satz 1"

/-- Verdict from the three § 6c Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (abzugVorgenommen gewinnermittlungAbs3OderDurchschnitt verzeichnisAufgenommen : Bool) :
    StatutoryVerdict :=
  if abzugVorgenommen then
    (if gewinnermittlungAbs3OderDurchschnitt && verzeichnisAufgenommen
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.EstgS6c.Export
