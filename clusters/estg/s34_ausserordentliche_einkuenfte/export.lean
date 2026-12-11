import NormVM.DeonticCore

-- Public verified interface for the EStG § 34 Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS34.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s34_ausserordentliche_einkuenfte"
def statutoryCitation : String := "EStG § 34 Abs. 3"

/-- Verdict from the four § 34 Abs. 3 elements, in the same order as core.lean. -/
def evalVerdict (containsDisposalGain applicationFiled age55OrDisability reliefNotUsedBefore : Bool) :
    StatutoryVerdict :=
  if containsDisposalGain then
    (if applicationFiled && age55OrDisability && reliefNotUsedBefore
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS34.Export
