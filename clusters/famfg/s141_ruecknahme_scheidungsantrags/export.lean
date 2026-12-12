import NormVM.DeonticCore

-- Public verified interface for the FamFG § 141 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FamfgS141.Export

open NormVM.DeonticCore

def clusterId : String := "famfg_s141_ruecknahme_scheidungsantrags"
def statutoryCitation : String := "FamFG § 141"

/-- Verdict from the three § 141 elements, in the same order as core.lean. -/
def evalVerdict (scheidungsantragZurueckgenommen folgesacheKindeswohlSorgerecht
    folgesacheFortfuehrungErklaert : Bool) : StatutoryVerdict :=
  if scheidungsantragZurueckgenommen then
    (if !folgesacheKindeswohlSorgerecht && !folgesacheFortfuehrungErklaert
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FamfgS141.Export
