import NormVM.DeonticCore

-- Public verified interface for the FamFG § 74 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS74.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s74_entscheidung_ueber_rechtsbeschwerde"
def statutoryCitation : String := "FamFG § 74 Abs. 1"

/-- Verdict from the four § 74 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (rechtsbeschwerdeVorgelegt statthaft formUndFristGewahrt begruendet : Bool) :
    StatutoryVerdict :=
  if rechtsbeschwerdeVorgelegt then
    (if statthaft && formUndFristGewahrt && begruendet
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS74.Export
