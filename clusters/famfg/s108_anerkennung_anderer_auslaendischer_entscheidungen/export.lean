import NormVM.DeonticCore

-- Public verified interface for the FamFG § 108 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS108.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s108"
def statutoryCitation : String := "FamFG § 108 Abs. 2"

/-- Verdict from the three § 108 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (legalInterest nonMonetaryDecision adoptionMinorCarveOut : Bool) : StatutoryVerdict :=
  if legalInterest then
    (if nonMonetaryDecision && !adoptionMinorCarveOut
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

end NormVM.Clusters.FamfgS108.Export
