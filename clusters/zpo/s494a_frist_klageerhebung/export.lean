import NormVM.DeonticCore

-- Public verified interface for the ZPO § 494a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS494a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s494a_frist_klageerhebung"
def statutoryCitation : String := "ZPO § 494a Abs. 1"

/-- Verdict from the three § 494a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (rechtsstreitNichtAnhaengig beweiserhebungBeendet aufAntrag : Bool) :
    StatutoryVerdict :=
  if rechtsstreitNichtAnhaengig then
    (if beweiserhebungBeendet && aufAntrag then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS494a.Export
