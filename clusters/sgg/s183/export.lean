import NormVM.DeonticCore

-- Public verified interface for the SGG § 183 Kostenfreiheit cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS183.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s183"
def statutoryCitation : String := "SGG § 183 Satz 1 und 3 bis 4"

/-- Verdict from the five § 183 elements, in the same order as core.lean. -/
def evalVerdict (sggProceeding listedPerson equatedPerson partyCapacity overlongProceeding : Bool) :
    StatutoryVerdict :=
  if sggProceeding then
    (if (listedPerson || equatedPerson) && partyCapacity && !overlongProceeding
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS183.Export
