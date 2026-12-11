import NormVM.DeonticCore

-- Public verified interface for the KSchG § 1 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KschgS1Sozialauswahl.Export

open NormVM.DeonticCore

def clusterId : String := "kschg_s1_sozialauswahl"
def statutoryCitation : String := "KSchG § 1 Abs. 1"

/-- Verdict from the § 1 Abs. 1 inputs, in the same order as core.lean. -/
def evalVerdict (cancellationOfEmployee uninterruptedSameEnterprise : Bool) (tenureMonths : Int)
    (sociallyUnjustified : Bool) : StatutoryVerdict :=
  if cancellationOfEmployee then
    (if (uninterruptedSameEnterprise && (6 < tenureMonths) && sociallyUnjustified)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 7 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 3 true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 7 true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.KschgS1Sozialauswahl.Export
