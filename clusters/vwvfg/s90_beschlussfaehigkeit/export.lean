import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 90 Abs. 1 Satz 1 cluster (committee quorum).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS90.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s90_beschlussfaehigkeit"
def statutoryCitation : String := "VwVfG § 90 Abs. 1 Satz 1"

/-- Verdict from the four § 90 Abs. 1 Satz 1 elements, in the same order as core.lean.
    The quorum is: more than half (2 * present > total) and at least three (present >= 3)
    of the voting members present, with all members summoned. -/
def evalVerdict (isCommittee allMembersSummoned : Bool) (votingMembersTotal votingMembersPresent : Int) :
    StatutoryVerdict :=
  if isCommittee then
    (if allMembersSummoned && decide (2 * votingMembersPresent > votingMembersTotal)
        && decide (votingMembersPresent ≥ 3)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 6 4 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 6 2 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 0 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS90.Export
