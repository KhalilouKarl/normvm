import NormVM.DeonticCore

-- Public verified interface for the BVFG § 99 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BvfgS99.Export

open NormVM.DeonticCore

def clusterId : String := "bvfg_s99_pflichtverletzung_verwaltungsangehoerigen"
def statutoryCitation : String := "BVFG § 99"

/-- Verdict from the three § 99 elements, in the same order as core.lean. -/
def evalVerdict (issuesCertificate officialExecutingAct knowsNoEntitlement : Bool) : StatutoryVerdict :=
  if issuesCertificate then
    (if officialExecutingAct && knowsNoEntitlement
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.BvfgS99.Export
