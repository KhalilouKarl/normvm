import NormVM.DeonticCore

-- Public verified interface for the EStG § 95 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS95.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s95_sonderfaelle_rueckzahlung"
def statutoryCitation : String := "EStG § 95"

/-- Verdict from the three § 95 elements, in the same order as core.lean. -/
def evalVerdict (residenceOutsideEuEwr ukResidenceSince20160622 contractBefore20160623 : Bool) :
    StatutoryVerdict :=
  if residenceOutsideEuEwr then
    (if ukResidenceSince20160622 && contractBefore20160623
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS95.Export
