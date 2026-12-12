import NormVM.DeonticCore

-- Public verified interface for the ZPO § 59 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS59.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s59"
def statutoryCitation : String := "ZPO § 59"

/-- Verdict from the three § 59 elements, in the same order as core.lean. -/
def evalVerdict (severalPersons legalCommunity sameFactualLegalGround : Bool) : StatutoryVerdict :=
  if severalPersons then
    (if legalCommunity || sameFactualLegalGround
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

end NormVM.Clusters.ZpoS59.Export
