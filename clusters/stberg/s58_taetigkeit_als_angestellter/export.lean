import NormVM.DeonticCore

-- Public verified interface for the StBerG § 58 Satz 2 Nr. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS58.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s58_taetigkeit_als_angestellter"
def statutoryCitation : String := "StBerG § 58 Satz 2 Nr. 4"

/-- Verdict from the three § 58 Satz 2 Nr. 4 elements, in the same order as core.lean. -/
def evalVerdict (employerCooperativeOrAssociation membersOnlyEligible
    purposeSupportFacilitiesOnly : Bool) : StatutoryVerdict :=
  if employerCooperativeOrAssociation then
    (if membersOnlyEligible && purposeSupportFacilitiesOnly
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS58.Export
