import NormVM.DeonticCore

-- Public verified interface for the ZPO § 116 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS116.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s116_partei_kraft_amtes_juristische"
def statutoryCitation : String := "ZPO § 116 Nr. 2"

/-- Verdict from the four § 116 Nr. 2 elements, in the same order as core.lean. -/
def evalVerdict (isLegalPersonOrAssociation foundedAndSeatedInScope
    costsNotRaisableByEntityOrBeneficiaries omissionContraryToGeneralInterests : Bool) :
    StatutoryVerdict :=
  if isLegalPersonOrAssociation then
    (if foundedAndSeatedInScope && costsNotRaisableByEntityOrBeneficiaries
        && omissionContraryToGeneralInterests
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS116.Export
