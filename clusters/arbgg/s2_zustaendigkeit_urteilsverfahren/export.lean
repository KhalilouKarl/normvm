import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 2 Abs. 1 Nr. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS2.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s2_zustaendigkeit_urteilsverfahren"
def statutoryCitation : String := "ArbGG § 2 Abs. 1 Nr. 3"

/-- Verdict from the three elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (buergerlichRechtsstreit arbeitnehmerArbeitgeber arbeitsverhaeltnisBezug : Bool) :
    StatutoryVerdict :=
  if buergerlichRechtsstreit then
    (if arbeitnehmerArbeitgeber && arbeitsverhaeltnisBezug
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbggS2.Export
