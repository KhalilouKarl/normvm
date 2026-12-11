import NormVM.DeonticCore

-- Public verified interface for the StBerG § 36 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS36.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s36_voraussetzungen_zulassung_pruefung"
def statutoryCitation : String := "StBerG § 36 Abs. 1 Satz 1"

/-- Verdict from the three § 36 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (admissionRequested degreeCompleted practicePeriodMet : Bool) : StatutoryVerdict :=
  if admissionRequested then
    (if degreeCompleted && practicePeriodMet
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

end NormVM.Clusters.StbergS36.Export
