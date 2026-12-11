import NormVM.DeonticCore

-- Public verified interface for the ArbGG § 46 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbggS46.Export

open NormVM.DeonticCore

def clusterId : String := "arbgg_s46_grundsatz"
def statutoryCitation : String := "ArbGG § 46 Abs. 2 Satz 1"

/-- Verdict from the three § 46 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (urteilsverfahren ersterRechtszug keinAbweichendesArbgg : Bool) :
    StatutoryVerdict :=
  if urteilsverfahren then
    (if ersterRechtszug && keinAbweichendesArbgg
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

end NormVM.Clusters.ArbggS46.Export
