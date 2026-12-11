import NormVM.DeonticCore

-- Public verified interface for the FGO § 126 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS126.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s126"
def statutoryCitation : String := "FGO § 126 Abs. 4"

/-- Verdict from the two § 126 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (rechtsverletzungInGruenden richtigAusAnderenGruenden : Bool) :
    StatutoryVerdict :=
  if rechtsverletzungInGruenden then
    (if richtigAusAnderenGruenden then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FgoS126.Export
