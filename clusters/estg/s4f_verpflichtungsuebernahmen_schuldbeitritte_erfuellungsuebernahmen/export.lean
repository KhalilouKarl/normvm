import NormVM.DeonticCore

-- Public verified interface for the EStG § 4f Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS4f.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s4f_verpflichtungsuebernahmen_schuldbeitritte_erfuellungsuebernahmen"
def statutoryCitation : String := "EStG § 4f Abs. 1"

/-- Verdict from the three § 4f Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (obligationTransferred transferorRecognitionRestricted distributionExclusionCase : Bool) :
    StatutoryVerdict :=
  if obligationTransferred then
    (if transferorRecognitionRestricted && !distributionExclusionCase
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS4f.Export
