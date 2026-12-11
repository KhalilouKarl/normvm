import NormVM.DeonticCore

-- Public verified interface for the StPO § 354 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS354.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s354_eigene_entscheidung_sache_zurueckverweisung"
def statutoryCitation : String := "StPO § 354 Abs. 1"

/-- Verdict from the four § 354 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (quashedForLawViolationOnly noFurtherFactualDiscussion
    outcomeAcquittalDiscontinuanceOrFixedPenalty prosecutionMotionLowestOrNoPenalty : Bool) :
    StatutoryVerdict :=
  if quashedForLawViolationOnly then
    (if (noFurtherFactualDiscussion && outcomeAcquittalDiscontinuanceOrFixedPenalty)
        || prosecutionMotionLowestOrNoPenalty
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StpoS354.Export
