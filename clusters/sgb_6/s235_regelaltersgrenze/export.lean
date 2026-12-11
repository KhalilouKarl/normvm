import NormVM.DeonticCore

-- Public verified interface for the SGB 6 § 235 Regelaltersgrenze cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SgbSixS235Regelaltersgrenze.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_6_s235_regelaltersgrenze"
def statutoryCitation : String := "SGB 6 § 235 Abs. 1"

/-- Verdict from the cohort gate, E1, E2 and completed age, in the same order as core.lean. -/
def evalVerdict (bornBefore1964 regelaltersgrenzeReached wartezeitFulfilled : Bool)
    (ageYears : Int) : StatutoryVerdict :=
  if bornBefore1964 then
    (if regelaltersgrenzeReached && wartezeitFulfilled && decide (65 ≤ ageYears)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true 65 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true 64 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true 30 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SgbSixS235Regelaltersgrenze.Export
