import NormVM.DeonticCore

-- Public verified interface for the ZPO § 805 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS805.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s805_klage_vorzugsweise_befriedigung"
def statutoryCitation : String := "ZPO § 805 Abs. 1 Satz 1"

/-- Verdict from the three § 805 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (seizureOfChattel thirdPartyNotPossessor pfandOrVorzugsrecht : Bool) :
    StatutoryVerdict :=
  if seizureOfChattel then
    (if thirdPartyNotPossessor && pfandOrVorzugsrecht
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.ZpoS805.Export
