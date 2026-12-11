import NormVM.DeonticCore

-- Public verified interface for the TVG § 4a Abs. 2 Satz 2 Halbsatz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TvgS4a.Export

open NormVM.DeonticCore

def clusterId : String := "tvg_s4a_tarifkollision"
def statutoryCitation : String := "TVG § 4a Abs. 2 Satz 2 Halbsatz 2"

/-- Verdict from the three § 4a elements, in the same order as core.lean. -/
def evalVerdict (collisionOfAgreements groupCoveredByOtherTv interestsNotConsidered : Bool) :
    StatutoryVerdict :=
  if collisionOfAgreements then
    (if groupCoveredByOtherTv && interestsNotConsidered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TvgS4a.Export
