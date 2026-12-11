import NormVM.DeonticCore

-- Public verified interface for the AktG § 199 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS199.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s199_ausgabe_bezugsaktien"
def statutoryCitation : String := "AktG § 199 Abs. 2"

/-- Verdict from the three § 199 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (issuedAgainstConvertibleBonds differenceCovered
    bondTotalReachesMinIssueAmount : Bool) : StatutoryVerdict :=
  if issuedAgainstConvertibleBonds then
    (if differenceCovered || bondTotalReachesMinIssueAmount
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

end NormVM.Clusters.AktgS199.Export
