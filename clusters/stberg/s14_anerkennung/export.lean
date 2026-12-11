import NormVM.DeonticCore

-- Public verified interface for the StBerG § 14 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS14.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s14_anerkennung"
def statutoryCitation : String := "StBerG § 14 Abs. 2"

/-- Verdict from the five § 14 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (recognitionSought registeredInRegister statuteMeets18
    adviceOfficeEstablished liabilityInsuranceProven : Bool) : StatutoryVerdict :=
  if recognitionSought then
    (if registeredInRegister && statuteMeets18 && adviceOfficeEstablished
        && liabilityInsuranceProven
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS14.Export
