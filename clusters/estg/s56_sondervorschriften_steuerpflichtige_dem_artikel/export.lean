import NormVM.DeonticCore

-- Public verified interface for the EStG § 56 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS56.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s56_sondervorschriften_steuerpflichtige_dem_artikel"
def statutoryCitation : String := "EStG § 56"

/-- Verdict from the three § 56 elements, in the same order as core.lean.
    The date is an integer in YYYYMMDD form. -/
def evalVerdict (taxpayerEast1990 buildingInEastArea : Bool) (acquisitionDate : Int) :
    StatutoryVerdict :=
  if taxpayerEast1990 then
    (if buildingInEastArea && decide (19901231 < acquisitionDate)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 19910101 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 19901231 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 19910101 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS56.Export
