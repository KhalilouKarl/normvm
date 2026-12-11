import NormVM.DeonticCore

-- Public verified interface for the EStG § 10f Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS10f.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s10f_steuerbeguenstigung_zu_eigenen_wohnzwecken"
def statutoryCitation : String := "EStG § 10f Abs. 1"

/-- Verdict from the five § 10f Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (expensesOnOwnBuilding requirements7hOr7iMet usedForOwnResidence
    includedInBase erhoehteAbsetzungenTaken : Bool) : StatutoryVerdict :=
  if expensesOnOwnBuilding then
    (if requirements7hOr7iMet && usedForOwnResidence && !includedInBase
        && !erhoehteAbsetzungenTaken
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS10f.Export
