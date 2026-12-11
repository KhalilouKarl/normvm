import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 7 Abs. 4 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS7.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s7_kerngebiete"
def statutoryCitation : String := "BauNVO § 7 Abs. 4 Satz 1"

/-- Verdict from the four modelled elements, in the same order as core.lean. -/
def evalVerdict (teilKerngebiet besondereGruende wohnungenOberhalb wohnanteil : Bool) :
    StatutoryVerdict :=
  if teilKerngebiet then
    (if besondereGruende && (wohnungenOberhalb || wohnanteil)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_holds_alt2_witness :
    evalVerdict true true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS7.Export
