import NormVM.DeonticCore

-- Public verified interface for the VwGO § 146 Abs. 1 Beschwerde cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS146.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s146"
def statutoryCitation : String := "VwGO § 146 Abs. 1"

/-- Verdict from the four § 146 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (nonFinalDecision issuedByCourtOrJudge partyOrAffected noOtherStatutoryRule : Bool) :
    StatutoryVerdict :=
  if nonFinalDecision then
    (if issuedByCourtOrJudge && partyOrAffected && noOtherStatutoryRule
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS146.Export
