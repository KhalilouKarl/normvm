import NormVM.DeonticCore

-- Public verified interface for the AktG § 180 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS180.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s180_zustimmung_betroffenen_aktionaere"
def statutoryCitation : String := "AktG § 180"

/-- Verdict from the three § 180 elements, in the same order as manifest.json. -/
def evalVerdict (imposesSideObligations bindsShareTransferToCompanyConsent
    allAffectedShareholdersConsented : Bool) : StatutoryVerdict :=
  if imposesSideObligations || bindsShareTransferToCompanyConsent then
    (if allAffectedShareholdersConsented then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS180.Export
