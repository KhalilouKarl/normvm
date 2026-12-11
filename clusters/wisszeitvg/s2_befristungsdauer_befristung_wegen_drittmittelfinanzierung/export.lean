import NormVM.DeonticCore

-- Public verified interface for the WissZeitVG § 2 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.WisszeitvgS2.Export

open NormVM.DeonticCore

def clusterId : String := "wisszeitvg_s2_befristungsdauer_befristung_wegen_drittmittelfinanzierung"
def statutoryCitation : String := "WissZeitVG § 2 Abs. 2"

/-- Verdict from the four Abs. 2 conditions, in the same order as core.lean. -/
def evalVerdict (thirdPartyFunded personnelInScope fundingApproved employedPerPurpose : Bool) :
    StatutoryVerdict :=
  if thirdPartyFunded then
    (if personnelInScope && fundingApproved && employedPerPurpose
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

end NormVM.Clusters.WisszeitvgS2.Export
