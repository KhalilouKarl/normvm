import NormVM.DeonticCore

-- Public verified interface for the ZPO § 178 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS178.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s178_ersatzzustellung_wohnung_geschaeftsraeumen_einrichtungen"
def statutoryCitation : String := "ZPO § 178 Abs. 1"

/-- Verdict from the four § 178 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (notFoundAtPlace handedToHomeAdult handedToBusinessEmployee handedToCommunityHead : Bool) :
    StatutoryVerdict :=
  if notFoundAtPlace then
    (if handedToHomeAdult || handedToBusinessEmployee || handedToCommunityHead
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS178.Export
