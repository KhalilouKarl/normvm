import NormVM.DeonticCore

-- Public verified interface for the PatG § 9 Satz 2 Nr. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.PatgS9.Export

open NormVM.DeonticCore

def clusterId : String := "patg_s9"
def statutoryCitation : String := "PatG § 9 Nr. 1"

/-- Verdict from the four § 9 Nr. 1 elements, in the same order as core.lean. -/
def evalVerdict (patentedProduct thirdParty withoutConsent listedAct : Bool) :
    StatutoryVerdict :=
  if patentedProduct then
    (if thirdParty && withoutConsent && listedAct
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.PatgS9.Export
