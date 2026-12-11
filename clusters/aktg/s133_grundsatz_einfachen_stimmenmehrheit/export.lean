import NormVM.DeonticCore

-- Public verified interface for the AktG § 133 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS133.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s133_grundsatz_einfachen_stimmenmehrheit"
def statutoryCitation : String := "AktG § 133 Abs. 1"

/-- Verdict from the three § 133 Abs. 1 elements, in the same order as core.lean and manifest.json. -/
def evalVerdict (hvResolution majorityOfVotesCast higherRequirementSet : Bool) : StatutoryVerdict :=
  if hvResolution then
    (if majorityOfVotesCast && !higherRequirementSet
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

end NormVM.Clusters.AktgS133.Export
