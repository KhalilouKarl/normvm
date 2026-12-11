import NormVM.DeonticCore

-- Public verified interface for the EStG § 26a Abs. 2 Satz 2 and 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS26a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s26a_einzelveranlagung_ehegatten"
def statutoryCitation : String := "EStG § 26a Abs. 2 Satz 2 und 3"

/-- Verdict from the four § 26a Abs. 2 Satz 2 and 3 elements, in the same order as core.lean. -/
def evalVerdict (halvingExpenseKind jointApplication bearerApplication justifiedIndividualCase : Bool) :
    StatutoryVerdict :=
  if halvingExpenseKind then
    (if jointApplication || (bearerApplication && justifiedIndividualCase)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS26a.Export
