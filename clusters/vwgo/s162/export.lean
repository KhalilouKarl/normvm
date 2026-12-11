import NormVM.DeonticCore

-- Public verified interface for the VwGO § 162 Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS162.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s162"
def statutoryCitation : String := "VwGO § 162 Abs. 2 Satz 2"

/-- Verdict from the two elements, in the same order as core.lean. -/
def evalVerdict (preProcedureHeld courtDeclaredNecessary : Bool) : StatutoryVerdict :=
  if preProcedureHeld then
    (if courtDeclaredNecessary then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS162.Export
