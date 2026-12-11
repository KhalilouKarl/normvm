import NormVM.DeonticCore

-- Public verified interface for the StBerG § 40 Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS40.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s40_bestellende_steuerberaterkammer_bestellungsverfahren"
def statutoryCitation : String := "StBerG § 40 Abs. 2 Satz 2"

/-- Verdict from the five § 40 Abs. 2 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (applicationAfterExam notOrderlyFinances lacksPublicOfficeCapacity
    healthIncapacityNotTemporary justifiedConcernDuties : Bool) : StatutoryVerdict :=
  if applicationAfterExam then
    (if notOrderlyFinances || lacksPublicOfficeCapacity
        || healthIncapacityNotTemporary || justifiedConcernDuties
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS40.Export
