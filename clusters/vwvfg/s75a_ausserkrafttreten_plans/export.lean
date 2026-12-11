import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 75a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS75a.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s75a_ausserkrafttreten_plans"
def statutoryCitation : String := "VwVfG § 75a Abs. 1"

/-- Verdict from the three § 75a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (planUnappealable implementationNotBegunWithinTenYears extendedOnApplication : Bool) :
    StatutoryVerdict :=
  if planUnappealable then
    (if implementationNotBegunWithinTenYears && !extendedOnApplication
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

end NormVM.Clusters.VwvfgS75a.Export
