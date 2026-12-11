import NormVM.DeonticCore

-- Public verified interface for the ZPO § 29a cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS29a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s29a_ausschliesslicher_gerichtsstand_miet_oder"
def statutoryCitation : String := "ZPO § 29a"

/-- Verdict from the three § 29a elements, in the same order as core.lean.
    The Abs. 2 residential exclusion takes the case out of Abs. 1 (Silent). -/
def evalVerdict (rentalDisputeOverRooms roomsInCourtDistrict excludedResidential549 : Bool) :
    StatutoryVerdict :=
  if rentalDisputeOverRooms && !excludedResidential549 then
    (if roomsInCourtDistrict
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

theorem export_excluded_silent_witness :
    evalVerdict true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS29a.Export
