import NormVM.DeonticCore

-- Public verified interface for the FGO § 118 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS118.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s118"
def statutoryCitation : String := "FGO § 118 Abs. 3 Satz 1"

/-- Verdict from the three elements, in the same order as the manifest elements. -/
def evalVerdict (proceduralGroundInvoked section115Nr1Met section115Nr2Met : Bool) :
    StatutoryVerdict :=
  if proceduralGroundInvoked then
    (if section115Nr1Met || section115Nr2Met
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FgoS118.Export
