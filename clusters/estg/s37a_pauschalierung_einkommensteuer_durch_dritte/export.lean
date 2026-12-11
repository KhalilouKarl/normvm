import NormVM.DeonticCore

-- Public verified interface for the EStG § 37a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS37a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s37a_pauschalierung_einkommensteuer_durch_dritte"
def statutoryCitation : String := "EStG § 37a Abs. 1 Satz 1"

/-- Verdict from the three § 37a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (sachpraemienGewaehrt aufAntrag teilNichtSteuerfrei : Bool) : StatutoryVerdict :=
  if sachpraemienGewaehrt then
    (if aufAntrag && teilNichtSteuerfrei
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS37a.Export
