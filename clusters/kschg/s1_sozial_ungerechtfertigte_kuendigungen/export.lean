import NormVM.DeonticCore

-- Public verified interface for the KSchG § 1 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KschgS1.Export

open NormVM.DeonticCore

def clusterId : String := "kschg_s1_sozial_ungerechtfertigte_kuendigungen"
def statutoryCitation : String := "KSchG § 1 Abs. 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (kuendigungArbeitnehmer : Bool) (wartezeitErfuellt : Bool) (sozialUngerechtfertigt : Bool) :
    StatutoryVerdict :=
  if (kuendigungArbeitnehmer && wartezeitErfuellt) then
    (if sozialUngerechtfertigt then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.KschgS1.Export
