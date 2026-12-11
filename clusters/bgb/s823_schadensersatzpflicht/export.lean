import NormVM.DeonticCore

-- Public verified interface for the BGB § 823 Abs. 1 Schadensersatzpflicht cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS823.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s823_schadensersatzpflicht"
def statutoryCitation : String := "BGB § 823 Abs. 1"

/-- Verdict from the four § 823 Abs. 1 elements, in the same order as the manifest. -/
def evalVerdict (protectedInterestViolated faultIntentOrNegligence wrongful damageArising : Bool) :
    StatutoryVerdict :=
  if protectedInterestViolated then
    (if faultIntentOrNegligence && wrongful && damageArising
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

end NormVM.Clusters.BgbS823.Export
