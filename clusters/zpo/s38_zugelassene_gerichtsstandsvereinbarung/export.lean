import NormVM.DeonticCore

-- Public verified interface for the ZPO § 38 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS38.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s38_zugelassene_gerichtsstandsvereinbarung"
def statutoryCitation : String := "ZPO § 38 Abs. 2"

/-- Verdict from the three § 38 Abs. 2 elements, in the same order as manifest.json. -/
def evalVerdict (partyWithoutDomesticVenue agreementWritten courtRestrictionMet : Bool) :
    StatutoryVerdict :=
  if partyWithoutDomesticVenue then
    (if agreementWritten && courtRestrictionMet then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS38.Export
