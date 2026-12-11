import NormVM.DeonticCore

-- Public verified interface for the AktG § 10 Abs. 1 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS10.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s10_aktien_zwischenscheine"
def statutoryCitation : String := "AktG § 10 Abs. 1 Satz 2"

/-- Verdict from the six § 10 Abs. 1 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (bearerFormChosen listedCompany certificateClaimExcluded
    collectiveCertificateDeposited securitisationExcluded registeredInCentralRegister : Bool) :
    StatutoryVerdict :=
  if bearerFormChosen then
    (if listedCompany || (certificateClaimExcluded && collectiveCertificateDeposited)
        || (securitisationExcluded && registeredInCentralRegister)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS10.Export
