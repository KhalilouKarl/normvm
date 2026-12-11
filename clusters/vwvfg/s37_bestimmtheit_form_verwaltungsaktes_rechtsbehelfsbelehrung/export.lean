import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 37 Abs. 3 form cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS37.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s37_bestimmtheit_form_verwaltungsaktes_rechtsbehelfsbelehrung"
def statutoryCitation : String := "VwVfG § 37 Abs. 3"

/-- Verdict from the three § 37 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (writtenOrElectronic authorityIdentified signedOrNameReproduced : Bool) :
    StatutoryVerdict :=
  if writtenOrElectronic then
    (if authorityIdentified && signedOrNameReproduced
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS37.Export
