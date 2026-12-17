import NormVM.DeonticCore

-- Public verified interface for the TierSchG § 16a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.TierschgS16a.Export

open NormVM.DeonticCore

def clusterId : String := "tierschg_s16a"
def statutoryCitation : String := "TierSchG § 16a Abs. 2 Satz 1"

/-- Verdict from the three § 16a Abs. 2 conditions, in the same order as core.lean. -/
def evalVerdict (notifiableTrial complianceNotEnsured defectNotRemedied : Bool) :
    StatutoryVerdict :=
  if notifiableTrial then
    (if complianceNotEnsured && defectNotRemedied
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.TierschgS16a.Export
