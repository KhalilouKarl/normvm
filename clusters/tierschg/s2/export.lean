import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS2.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s2"
def statutoryCitation : String := "TierSchG § 2"

/-- Verdict from the trigger and the three Nr. 1 to Nr. 3 conditions, in the same order as core.lean. -/
def evalVerdict (holdsOrCares appropriateCare movementNotRestricted knowledgeSkills : Bool) :
    StatutoryVerdict :=
  if holdsOrCares then
    (if appropriateCare && movementNotRestricted && knowledgeSkills
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TierschgS2.Export
