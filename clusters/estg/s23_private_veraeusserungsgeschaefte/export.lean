import NormVM.DeonticCore

-- Public verified interface for the EStG § 23 Abs. 1 Satz 1 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS23.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s23_private_veraeusserungsgeschaefte"
def statutoryCitation : String := "EStG § 23 Abs. 1 Satz 1 Nr. 2, Satz 2 und Satz 4"

/-- Verdict from the five elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (veraeusserungAnderes zeitEinJahr zeitZehnJahre einkuenfte taeglich : Bool) :
    StatutoryVerdict :=
  if veraeusserungAnderes then
    (if (!taeglich) && (zeitEinJahr || (einkuenfte && zeitZehnJahre))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS23.Export
