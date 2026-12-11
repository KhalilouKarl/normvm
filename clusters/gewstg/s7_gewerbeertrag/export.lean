import NormVM.DeonticCore

-- Public verified interface for the GewStG § 7 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GewstgS7.Export

open NormVM.DeonticCore

def clusterId : String := "gewstg_s7_gewerbeertrag"
def statutoryCitation : String := "GewStG § 7 Satz 2"

/-- Verdict from the three conditions, in the same order as the manifest elements. -/
def evalVerdict (disposalOrAbandonment listedObject naturalPersonShare : Bool) :
    StatutoryVerdict :=
  if disposalOrAbandonment then
    (if listedObject && !naturalPersonShare
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GewstgS7.Export
