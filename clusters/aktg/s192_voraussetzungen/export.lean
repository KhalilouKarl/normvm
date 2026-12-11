import NormVM.DeonticCore

-- Public verified interface for the AktG § 192 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS192.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s192_voraussetzungen"
def statutoryCitation : String := "AktG § 192 Abs. 3 Satz 1"

/-- Verdict from the four § 192 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (conditionalCapitalResolution exceptionSatz2Or3 : Bool)
    (conditionalNominalCents grundkapitalCents : Int) : StatutoryVerdict :=
  if conditionalCapitalResolution then
    (if exceptionSatz2Or3 || decide (conditionalNominalCents * 100 ≤ grundkapitalCents * 60)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false 6000 10000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 6001 10000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 6000 10000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS192.Export
