import NormVM.DeonticCore

-- Public verified interface for the BGB § 68 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS68.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s68_vertrauensschutz_durch_vereinsregister"
def statutoryCitation : String := "BGB § 68 Satz 1 und 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (geschaeftMitBisherigemVorstand : Bool) (eingetragen : Bool) (demDrittenBekannt : Bool) (unkenntnisFahrlaessig : Bool) :
    StatutoryVerdict :=
  if geschaeftMitBisherigemVorstand then
    (if (demDrittenBekannt || (eingetragen && unkenntnisFahrlaessig)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS68.Export
