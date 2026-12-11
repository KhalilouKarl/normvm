import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 3a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS3a.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s3a_elektronische_kommunikation"
def statutoryCitation : String := "VwVfG § 3a Abs. 2"

/-- Verdict from the four § 3a Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (writtenFormRequired otherRuleDetermined qesSigned pseudonymSignature : Bool) :
    StatutoryVerdict :=
  if writtenFormRequired then
    (if !otherRuleDetermined && qesSigned && !pseudonymSignature
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS3a.Export
