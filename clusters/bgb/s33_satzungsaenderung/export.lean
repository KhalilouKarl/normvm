import NormVM.DeonticCore

-- Public verified interface for the BGB § 33 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS33.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s33_satzungsaenderung"
def statutoryCitation : String := "BGB § 33 Abs. 1 Satz 1"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (aendertSatzung : Bool) (jaAnteilBps : Int) :
    StatutoryVerdict :=
  if aendertSatzung then
    (if decide (jaAnteilBps ≥ 7500) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 7500 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 0 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 7500 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS33.Export
