import NormVM.DeonticCore

-- Public verified interface for the StBerG § 4 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS4.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s4_lohnsteuerhilfevereine"
def statutoryCitation : String := "StBerG § 4 Abs. 1"

/-- Verdict from the four § 4 elements, in the same order as core.lean. -/
def evalVerdict (helpInTaxMatters memberIncomeListed memberExcludedIncome excludedIncomeExempt : Bool) :
    StatutoryVerdict :=
  if helpInTaxMatters then
    (if memberIncomeListed && (!memberExcludedIncome || excludedIncomeExempt)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS4.Export
