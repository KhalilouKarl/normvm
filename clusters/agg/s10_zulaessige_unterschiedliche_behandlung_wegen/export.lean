import NormVM.DeonticCore

-- Public verified interface for the AGG § 10 cluster (age justification test).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AggS10.Export

open NormVM.DeonticCore

def clusterId : String := "agg_s10_zulaessige_unterschiedliche_behandlung_wegen"
def statutoryCitation : String := "AGG § 10 Satz 1 und 2"

/-- Verdict from the four § 10 elements, in the same order as the manifest. -/
def evalVerdict (ageDifferential objectiveAndAppropriate legitimateAim meansAppropriateNecessary : Bool) :
    StatutoryVerdict :=
  if ageDifferential then
    (if objectiveAndAppropriate && legitimateAim && meansAppropriateNecessary
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AggS10.Export
