import NormVM.DeonticCore

-- Public verified interface for the VwGO § 114 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS114.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s114"
def statutoryCitation : String := "VwGO § 114 Satz 1"

/-- Verdict from the four § 114 elements, in the same order as manifest.json elements. -/
def evalVerdict (discretion_granted measure_reviewed limits_exceeded purpose_missed : Bool) :
    StatutoryVerdict :=
  if discretion_granted then
    (if measure_reviewed && (limits_exceeded || purpose_missed)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS114.Export
