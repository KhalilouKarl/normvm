import NormVM.DeonticCore

-- Public verified interface for the StBerG § 4a Abs. 1 and Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS4a.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s4a_vereine_land_forstwirten"
def statutoryCitation : String := "StBerG § 4a Abs. 1 und Abs. 2"

/-- Verdict from the five § 4a elements, in the same order as core.lean. -/
def evalVerdict (tax_help_is_statutory_task help_for_members help_within_statutory_scope
    provided_by_licensed_person excluded_business_or_freelance_income : Bool) : StatutoryVerdict :=
  if tax_help_is_statutory_task then
    (if help_for_members && help_within_statutory_scope && provided_by_licensed_person
        && !excluded_business_or_freelance_income
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS4a.Export
