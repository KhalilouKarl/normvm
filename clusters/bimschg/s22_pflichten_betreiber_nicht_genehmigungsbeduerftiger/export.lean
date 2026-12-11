import NormVM.DeonticCore

-- Public verified interface for the BImSchG § 22 Abs. 1a cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BimschgS22.Export

open NormVM.DeonticCore

def clusterId : String := "bimschg_s22_pflichten_betreiber_nicht_genehmigungsbeduerftiger"
def statutoryCitation : String := "BImSchG § 22 Abs. 1a Satz 1 und 2"

/-- Verdict from the three § 22 Abs. 1a elements, in the same order as core.lean. -/
def evalVerdict (noiseImpact childFacility causedByChildren : Bool) : StatutoryVerdict :=
  if noiseImpact then
    (if childFacility && causedByChildren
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

end NormVM.Clusters.BimschgS22.Export
