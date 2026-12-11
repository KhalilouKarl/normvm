import NormVM.DeonticCore

-- Public verified interface for the AktG § 173 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS173.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s173_feststellung_durch_hauptversammlung"
def statutoryCitation : String := "AktG § 173 Abs. 3"

/-- Verdict from the three § 173 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (hvAmendsAuditedAnnualStatement reauditUnqualifiedOpinion
    opinionWithinTwoWeeks : Bool) : StatutoryVerdict :=
  if hvAmendsAuditedAnnualStatement then
    (if reauditUnqualifiedOpinion && opinionWithinTwoWeeks
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS173.Export
