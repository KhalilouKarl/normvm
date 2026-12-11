import NormVM.DeonticCore

-- Public verified interface for the FGO § 90 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS90.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s90"
def statutoryCitation : String := "FGO § 90 Abs. 1 und Abs. 2"

/-- Verdict from the four § 90 condition elements, in the same order as core.lean. -/
def evalVerdict (gerichtEntscheidet nichtsAnderesBestimmt istUrteil einverstaendnis : Bool) :
    StatutoryVerdict :=
  if gerichtEntscheidet then
    (if nichtsAnderesBestimmt && istUrteil && !einverstaendnis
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

end NormVM.Clusters.FgoS90.Export
