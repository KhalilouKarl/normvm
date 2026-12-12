import NormVM.DeonticCore

-- Public verified interface for the ZPO § 54 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS54.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s54_besondere_ermaechtigung_zu_prozesshandlungen"
def statutoryCitation : String := "ZPO § 54"

/-- Verdict from the three § 54 elements, in the same order as core.lean. -/
def evalVerdict (specialAuthorizationRequired generalAuthorizationGranted
    generallyPermittedWithoutAuthorization : Bool) : StatutoryVerdict :=
  if specialAuthorizationRequired then
    (if generalAuthorizationGranted || generallyPermittedWithoutAuthorization
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS54.Export
