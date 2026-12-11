import NormVM.DeonticCore

-- Public verified interface for the VwGO § 44a cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS44a.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s44a"
def statutoryCitation : String := "VwGO § 44a"

/-- Verdict from the three § 44a elements, in the same order as core.lean. -/
def evalVerdict (proceduralActRemedy actEnforceable addressedToNonparticipant : Bool) :
    StatutoryVerdict :=
  if proceduralActRemedy then
    (if !actEnforceable && !addressedToNonparticipant
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS44a.Export
