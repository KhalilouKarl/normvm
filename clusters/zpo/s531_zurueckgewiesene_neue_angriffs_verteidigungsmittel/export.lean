import NormVM.DeonticCore

-- Public verified interface for the ZPO § 531 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS531.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s531_zurueckgewiesene_neue_angriffs_verteidigungsmittel"
def statutoryCitation : String := "ZPO § 531 Abs. 2 Satz 1"

/-- Verdict from the four § 531 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (newMeansInAppeal overlookedInFirstInstance proceduralDefectInFirstInstance
    noPartyNegligence : Bool) : StatutoryVerdict :=
  if newMeansInAppeal then
    (if overlookedInFirstInstance || proceduralDefectInFirstInstance || noPartyNegligence
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS531.Export
