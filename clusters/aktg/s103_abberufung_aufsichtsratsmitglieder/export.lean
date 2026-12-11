import NormVM.DeonticCore

-- Public verified interface for the AktG § 103 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS103.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s103_abberufung_aufsichtsratsmitglieder"
def statutoryCitation : String := "AktG § 103 Abs. 1"

/-- Verdict from the three § 103 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (electedByHvUnbound removalBeforeTermEnd threeQuartersVotes : Bool) :
    StatutoryVerdict :=
  if electedByHvUnbound then
    (if removalBeforeTermEnd && threeQuartersVotes
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS103.Export
