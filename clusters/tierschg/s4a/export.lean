import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 4a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS4a.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s4a"
def statutoryCitation : String := "TierSchG § 4a Abs. 2"

/-- Verdict from the four § 4a Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (slaughterWithoutStunning emergencyStunningImpossible authorityPermitGranted
    regulationException : Bool) : StatutoryVerdict :=
  if slaughterWithoutStunning then
    (if emergencyStunningImpossible || authorityPermitGranted || regulationException
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TierschgS4a.Export
