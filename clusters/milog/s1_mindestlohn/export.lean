import NormVM.DeonticCore

-- Public verified interface for the MiLoG § 1 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.MilogS1Mindestlohn.Export

open NormVM.DeonticCore

def clusterId : String := "milog_s1_mindestlohn"
def statutoryCitation : String := "MiLoG § 1 Abs. 1"

/-- Verdict from the § 1 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (isEmployee employerPaysWage wageAtLeastMinimum : Bool) : StatutoryVerdict :=
  if isEmployee then
    (if employerPaysWage && wageAtLeastMinimum then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.MilogS1Mindestlohn.Export
