import NormVM.DeonticCore

-- Public verified interface for the StPO § 349 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS349.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s349_entscheidung_ohne_hauptverhandlung_durch"
def statutoryCitation : String := "StPO § 349 Abs. 2"

/-- Verdict from the four conditions, in the same order as core.lean. -/
def evalVerdict (antragStaatsanwaltschaft antragBegruendet einstimmigErachtet
    offensichtlichUnbegruendet : Bool) : StatutoryVerdict :=
  if antragStaatsanwaltschaft then
    (if antragBegruendet && einstimmigErachtet && offensichtlichUnbegruendet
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

end NormVM.Clusters.StpoS349.Export
