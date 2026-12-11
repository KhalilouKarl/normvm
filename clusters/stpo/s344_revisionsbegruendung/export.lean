import NormVM.DeonticCore

-- Public verified interface for the StPO § 344 Abs. 1 Revisionsbegründung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS344.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s344_revisionsbegruendung"
def statutoryCitation : String := "StPO § 344 Abs. 1"

/-- Verdict from the four § 344 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (judgmentContested extentDeclared annulmentRequested motionsReasoned : Bool) :
    StatutoryVerdict :=
  if judgmentContested then
    (if extentDeclared && annulmentRequested && motionsReasoned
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

end NormVM.Clusters.StpoS344.Export
