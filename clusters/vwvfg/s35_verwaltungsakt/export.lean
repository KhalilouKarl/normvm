import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 35 Verwaltungsakt cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS35.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s35_verwaltungsakt"
def statutoryCitation : String := "VwVfG § 35 Satz 1 und 2"

/-- Verdict from the five § 35 elements, in the same order as core.lean. -/
def evalVerdict (sovereignMeasure byAuthority individualOrGeneral publicLaw directExternal : Bool) :
    StatutoryVerdict :=
  if sovereignMeasure then
    (if byAuthority && individualOrGeneral && publicLaw && directExternal
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS35.Export
