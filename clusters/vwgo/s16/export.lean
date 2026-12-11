import NormVM.DeonticCore

-- Public verified interface for the VwGO § 16 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS16.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s16"
def statutoryCitation : String := "VwGO § 16"

/-- Verdict from the four VwGO § 16 elements, in the same order as core.lean. -/
def evalVerdict (at_ovg_or_vg qualified_person fixed_term_at_least_two_years
    term_not_longer_than_main_office : Bool) : StatutoryVerdict :=
  if at_ovg_or_vg then
    (if qualified_person && fixed_term_at_least_two_years && term_not_longer_than_main_office
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS16.Export
