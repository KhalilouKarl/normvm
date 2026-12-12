import NormVM.DeonticCore

-- Public verified interface for the ZPO § 241 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS241.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s241_unterbrechung_durch_prozessunfaehigkeit"
def statutoryCitation : String := "ZPO § 241 Abs. 1 Satz 1"

/-- Verdict from the three § 241 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (partyLosesCapacity representativeDiesOrAuthorityEnds partyRegainedCapacity : Bool) :
    StatutoryVerdict :=
  if partyLosesCapacity || representativeDiesOrAuthorityEnds then
    (if partyRegainedCapacity then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS241.Export
