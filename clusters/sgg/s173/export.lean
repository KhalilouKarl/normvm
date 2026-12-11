import NormVM.DeonticCore

-- Public verified interface for the SGG § 173 Sätze 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS173.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s173"
def statutoryCitation : String := "SGG § 173 Sätze 1 und 2"

/-- Verdict from the three SGG § 173 elements, in the same order as core.lean. -/
def evalVerdict (beschwerdeGegenSgEntscheidung fristGewahrt formEingehalten : Bool) :
    StatutoryVerdict :=
  if beschwerdeGegenSgEntscheidung then
    (if fristGewahrt && formEingehalten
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

end NormVM.Clusters.SggS173.Export
