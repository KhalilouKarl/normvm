import NormVM.DeonticCore

-- Public verified interface for the AktG § 56 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS56.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s56_keine_zeichnung_eigener_aktien"
def statutoryCitation : String := "AktG § 56 Abs. 4"

/-- Verdict from the three § 56 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (capitalIncreaseSharesSubscribed subscribedInViolationAbs1OrAbs2
    boardMemberProvesNoFault : Bool) : StatutoryVerdict :=
  if capitalIncreaseSharesSubscribed then
    (if subscribedInViolationAbs1OrAbs2 && !boardMemberProvesNoFault
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS56.Export
