import NormVM.DeonticCore

-- Public verified interface for the StBerG § 49 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS49.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s49_berufsausuebungsgesellschaften"
def statutoryCitation : String := "StBerG § 49 Abs. 2"

/-- Verdict from the four § 49 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (joint_practice_in_germany form_german_law form_european_company
    form_eu_eea_state_law : Bool) : StatutoryVerdict :=
  if joint_practice_in_germany then
    (if form_german_law || form_european_company || form_eu_eea_state_law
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

end NormVM.Clusters.StbergS49.Export
