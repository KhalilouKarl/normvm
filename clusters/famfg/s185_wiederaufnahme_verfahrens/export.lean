import NormVM.DeonticCore

-- Public verified interface for the FamFG § 185 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS185.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s185_wiederaufnahme_verfahrens"
def statutoryCitation : String := "FamFG § 185 Abs. 1"

/-- Verdict from the three § 185 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (new_paternity_opinion final_paternity_decision different_outcome : Bool) :
    StatutoryVerdict :=
  if new_paternity_opinion then
    (if final_paternity_decision && different_outcome
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS185.Export
