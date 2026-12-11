import NormVM.DeonticCore

-- Public verified interface for the GBO § 29 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GboS29.Export

open NormVM.DeonticCore

def clusterId : String := "gbo_s29"
def statutoryCitation : String := "GBO § 29 Abs. 1"

/-- Verdict from the three § 29 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (registrationSought declarationsByPublicDocument otherRequirementsEvidentOrProved : Bool) :
    StatutoryVerdict :=
  if registrationSought then
    (if declarationsByPublicDocument && otherRequirementsEvidentOrProved
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.GboS29.Export
