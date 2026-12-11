import NormVM.DeonticCore

-- Public verified interface for the BGB § 42 Abs. 2 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS42.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s42_insolvenz"
def statutoryCitation : String := "BGB § 42 Abs. 2 Satz 1 und 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (zahlungsunfaehig : Bool) (ueberschuldet : Bool) (antragVerzoegert : Bool) (verschulden : Bool) :
    StatutoryVerdict :=
  if (zahlungsunfaehig || ueberschuldet) then
    (if (antragVerzoegert && verschulden) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS42.Export
