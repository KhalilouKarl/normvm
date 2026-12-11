import NormVM.DeonticCore

-- Public verified interface for the EStG § 11 Abs. 2 Satz 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS11.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s11"
def statutoryCitation : String := "EStG § 11 Abs. 2 Satz 3"

/-- Verdict from the three § 11 Abs. 2 Satz 3 elements, in the same order as core.lean. -/
def evalVerdict (prepaidRentalExpense prepaymentExceedsFiveYears excludedDamnumDisagioMarktueblich : Bool) :
    StatutoryVerdict :=
  if prepaidRentalExpense then
    (if prepaymentExceedsFiveYears && !excludedDamnumDisagioMarktueblich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS11.Export
