import NormVM.DeonticCore

-- Public verified interface for the MiLoG § 1 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.
-- Amounts are in EUR cents. The 1000 used in the witnesses is an illustrative test value,
-- not the statutory amount.

namespace NormVM.Clusters.MilogS1Mindestlohn.Export

open NormVM.DeonticCore

def clusterId : String := "milog_s1_mindestlohn"
def statutoryCitation : String := "MiLoG § 1 Abs. 1"

/-- Verdict from the § 1 Abs. 1 inputs, in the same order as the MilogS1Facts structure in core.lean:
    isEmployee, employerPaysWage, hourlyWageCents, minimumWageCents. -/
def evalVerdict (isEmployee employerPaysWage : Bool) (hourlyWageCents minimumWageCents : Int) :
    StatutoryVerdict :=
  if isEmployee then
    (if employerPaysWage && decide (minimumWageCents ≤ hourlyWageCents) then
       StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 1000 1000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 999 1000 = StatutoryVerdict.negated := by
  decide

theorem export_negated_unpaid_witness :
    evalVerdict true false 1000 1000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 0 1000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.MilogS1Mindestlohn.Export
