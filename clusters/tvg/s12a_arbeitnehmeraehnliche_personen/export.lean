import NormVM.DeonticCore

-- Public verified interface for the TVG § 12a Abs. 1 Nr. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TvgS12a.Export

open NormVM.DeonticCore

def clusterId : String := "tvg_s12a_arbeitnehmeraehnliche_personen"
def statutoryCitation : String := "TVG § 12a Abs. 1 Nr. 1"

/-- Verdict from the four § 12a Abs. 1 Nr. 1 elements, in the same order as core.lean. -/
def evalVerdict (contractWorkForOthers economicallyDependentSociallyNeedy servicesPersonalNoEmployees
    dependentOnOnePerson : Bool) : StatutoryVerdict :=
  if contractWorkForOthers then
    (if economicallyDependentSociallyNeedy && servicesPersonalNoEmployees && dependentOnOnePerson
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

end NormVM.Clusters.TvgS12a.Export
