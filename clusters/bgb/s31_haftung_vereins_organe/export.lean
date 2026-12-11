import NormVM.DeonticCore

-- Public verified interface for the BGB § 31 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS31.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s31_haftung_vereins_organe"
def statutoryCitation : String := "BGB § 31"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (organHandelt : Bool) (inAusfuehrung : Bool) (ersatzpflichtigeHandlung : Bool) (dritterGeschaedigt : Bool) :
    StatutoryVerdict :=
  if organHandelt then
    (if (inAusfuehrung && ersatzpflichtigeHandlung && dritterGeschaedigt) then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.BgbS31.Export
