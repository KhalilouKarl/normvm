import NormVM.DeonticCore

-- Public verified interface for the StBerG § 17 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS17.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s17_abwicklung_schwebender_steuersachen"
def statutoryCitation : String := "StBerG § 17 Abs. 2"

/-- Verdict from the three § 17 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (appointmentInQuestion meets20Abs2Requirement hasInsuranceCover : Bool) :
    StatutoryVerdict :=
  if appointmentInQuestion then
    (if meets20Abs2Requirement && hasInsuranceCover
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.StbergS17.Export
