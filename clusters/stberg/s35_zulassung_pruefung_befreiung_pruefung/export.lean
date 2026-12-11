import NormVM.DeonticCore

-- Public verified interface for the StBerG § 35 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS35.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s35_zulassung_pruefung_befreiung_pruefung"
def statutoryCitation : String := "StBerG § 35 Abs. 1 Satz 1"

/-- Verdict from the three § 35 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (appointmentSought examPassed exemptedFromExam : Bool) : StatutoryVerdict :=
  if appointmentSought then
    (if examPassed || exemptedFromExam then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS35.Export
