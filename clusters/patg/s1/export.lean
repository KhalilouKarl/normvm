import NormVM.DeonticCore

-- Public verified interface for the PatG § 1 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PatgS1.Export

open NormVM.DeonticCore

def clusterId : String := "patg_s1"
def statutoryCitation : String := "PatG § 1 Abs. 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (erfindungTechnik : Bool) (neu : Bool) (erfinderischeTaetigkeit : Bool) (gewerblichAnwendbar : Bool) :
    StatutoryVerdict :=
  if erfindungTechnik then
    (if (neu && erfinderischeTaetigkeit && gewerblichAnwendbar) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PatgS1.Export
