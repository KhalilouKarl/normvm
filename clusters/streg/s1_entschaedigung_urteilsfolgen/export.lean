import NormVM.DeonticCore

-- Public verified interface for the StrEG § 1 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StregS1.Export

open NormVM.DeonticCore

def clusterId : String := "streg_s1_entschaedigung_urteilsfolgen"
def statutoryCitation : String := "StrEG § 1 Abs. 1"

/-- Verdict from the three StrEG § 1 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (schadenDurchVerurteilung verurteilungRechtskraeftig verurteilungFortgefallenOderGemildert : Bool) :
    StatutoryVerdict :=
  if schadenDurchVerurteilung then
    (if verurteilungRechtskraeftig && verurteilungFortgefallenOderGemildert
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

end NormVM.Clusters.StregS1.Export
