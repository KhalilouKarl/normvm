import NormVM.DeonticCore

-- Public verified interface for the EStG § 35c Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS35c.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s35c_steuerermaessigung_energetische_massnahmen_zu"
def statutoryCitation : String := "EStG § 35c Abs. 1"

/-- Verdict from the four § 35c Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (energeticMeasureListed buildingEuEeaLocated buildingOwnedResidentialUse
    buildingOlderThanTenYears : Bool) : StatutoryVerdict :=
  if energeticMeasureListed then
    (if buildingEuEeaLocated && buildingOwnedResidentialUse && buildingOlderThanTenYears
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS35c.Export
