import NormVM.DeonticCore

-- AGG § 3 Abs. 1 (unmittelbare Benachteiligung): public verified interface.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AggS3.Export

open NormVM.DeonticCore

def clusterId : String := "agg_s3_begriffsbestimmungen"
def statutoryCitation : String := "AGG § 3 Abs. 1"

/-- Verdict from the three § 3 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (protectedGround lessFavourableTreatment comparablePerson : Bool) :
    StatutoryVerdict :=
  if protectedGround then
    (if lessFavourableTreatment && comparablePerson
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

end NormVM.Clusters.AggS3.Export
