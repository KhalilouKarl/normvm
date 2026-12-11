import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 75 Abs. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS75.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s75_rechtswirkungen_planfeststellung"
def statutoryCitation : String := "VwVfG § 75 Abs. 5 Satz 1 und 2"

/-- Verdict from the four § 75 Abs. 5 elements, in the same order as core.lean. -/
def evalVerdict (claimFiled addressedToAuthority withinThreeYears thirtyYearsElapsed : Bool) :
    StatutoryVerdict :=
  if claimFiled then
    (if addressedToAuthority && withinThreeYears && !thirtyYearsElapsed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS75.Export
