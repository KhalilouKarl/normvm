import NormVM.DeonticCore

-- Public verified interface for the BetrAVG § 16 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetravgS16.Export

open NormVM.DeonticCore

def clusterId : String := "betravg_s16_anpassungspruefungspflicht"
def statutoryCitation : String := "BetrAVG § 16 Abs. 1"

/-- Verdict from the three § 16 Abs. 1 elements, in the same order as the manifest elements. -/
def evalVerdict (ongoingPensionBenefits employerIsObligor threeYearIntervalReached : Bool) :
    StatutoryVerdict :=
  if ongoingPensionBenefits then
    (if employerIsObligor && threeYearIntervalReached
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetravgS16.Export
