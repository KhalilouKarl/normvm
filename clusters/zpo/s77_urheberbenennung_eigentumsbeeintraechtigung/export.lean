import NormVM.DeonticCore

-- Public verified interface for the ZPO § 77 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS77.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s77_urheberbenennung_eigentumsbeeintraechtigung"
def statutoryCitation : String := "ZPO § 77"

/-- Verdict from the three § 77 elements, in the same order as core.lean. -/
def evalVerdict (removalOrInjunctionClaim claimantOwnerOrRightholder
    defendantClaimsThirdPartyRight : Bool) : StatutoryVerdict :=
  if removalOrInjunctionClaim then
    (if claimantOwnerOrRightholder && defendantClaimsThirdPartyRight
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS77.Export
