import NormVM.DeonticCore

-- Public verified interface for the FamFG § 33 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS33.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s33_persoenliches_erscheinen_beteiligten"
def statutoryCitation : String := "FamFG § 33 Abs. 3 Satz 1"

/-- Verdict from the three § 33 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (absentFromTermin dulySummoned unexcused : Bool) : StatutoryVerdict :=
  if absentFromTermin then
    (if dulySummoned && unexcused then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS33.Export
