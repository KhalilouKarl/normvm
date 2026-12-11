import NormVM.DeonticCore

-- Public verified interface for the BGB § 32 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS32.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s32_mitgliederversammlung_beschlussfassung"
def statutoryCitation : String := "BGB § 32 Abs. 3"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (ohneVersammlung : Bool) (alleZugestimmt : Bool) (textform : Bool) :
    StatutoryVerdict :=
  if ohneVersammlung then
    (if (alleZugestimmt && textform) then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.BgbS32.Export
