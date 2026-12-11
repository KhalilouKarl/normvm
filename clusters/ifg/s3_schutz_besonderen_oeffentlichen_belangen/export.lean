import NormVM.DeonticCore

-- Public verified interface for the IFG § 3 (Nr. 1) cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfgS3.Export

open NormVM.DeonticCore

def clusterId : String := "ifg_s3_schutz_besonderen_oeffentlichen_belangen"
def statutoryCitation : String := "IFG § 3 Nr. 1"

/-- Verdict from the three § 3 Nr. 1 elements, in the same order as manifest.json. -/
def evalVerdict (accessClaimOnInformation disclosureMayHaveAdverseEffects affectedInterestListed : Bool) :
    StatutoryVerdict :=
  if accessClaimOnInformation then
    (if disclosureMayHaveAdverseEffects && affectedInterestListed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfgS3.Export
