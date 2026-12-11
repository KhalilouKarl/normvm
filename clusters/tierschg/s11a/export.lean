import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 11a Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS11a.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s11a"
def statutoryCitation : String := "TierSchG § 11a Abs. 3"

/-- Verdict from the three § 11a Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (breedsDogsCatsPrimates intendedResearchPurpose intended6124Purpose : Bool) :
    StatutoryVerdict :=
  if breedsDogsCatsPrimates then
    (if intendedResearchPurpose || intended6124Purpose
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

end NormVM.Clusters.TierschgS11a.Export
