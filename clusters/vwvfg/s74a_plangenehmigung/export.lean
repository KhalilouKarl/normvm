import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 74a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS74a.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s74a_plangenehmigung"
def statutoryCitation : String := "VwVfG § 74a Abs. 1"

/-- Verdict from the four § 74a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (anstellePlanfeststellung rechteUnberuehrtOderEinverstanden benehmenHergestellt
    keineAndereOeffentlichkeitsbeteiligung : Bool) : StatutoryVerdict :=
  if anstellePlanfeststellung then
    (if rechteUnberuehrtOderEinverstanden && benehmenHergestellt
        && keineAndereOeffentlichkeitsbeteiligung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS74a.Export
