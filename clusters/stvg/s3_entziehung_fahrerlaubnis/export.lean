import NormVM.DeonticCore

-- Public verified interface for the StVG § 3 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StvgS3.Export

open NormVM.DeonticCore

def clusterId : String := "stvg_s3_entziehung_fahrerlaubnis"
def statutoryCitation : String := "StVG § 3 Abs. 3 Satz 1 und 2"

/-- Verdict from the three § 3 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (criminalProceedingPending s69WithdrawalInConsideration serviceLicenceException : Bool) :
    StatutoryVerdict :=
  if criminalProceedingPending then
    (if s69WithdrawalInConsideration && !serviceLicenceException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StvgS3.Export
