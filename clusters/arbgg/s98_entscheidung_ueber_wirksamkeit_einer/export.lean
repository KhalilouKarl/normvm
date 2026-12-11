import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 98 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS98.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s98_entscheidung_ueber_wirksamkeit_einer"
def statutoryCitation : String := "ArbGG § 98 Abs. 1"

/-- Verdict from the four elements of Abs. 1, in the same order as core.lean. -/
def evalVerdict (inScope2a1Nr5 applicantEligible claimsRightsViolatedOrImminent claimAfterPublication : Bool) :
    StatutoryVerdict :=
  if inScope2a1Nr5 then
    (if applicantEligible && claimsRightsViolatedOrImminent && claimAfterPublication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS98.Export
