import NormVM.DeonticCore

-- Public verified interface for the EStG § 7h Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS7h.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s7h_erhoehte_absetzungen_gebaeuden_sanierungsgebieten"
def statutoryCitation : String := "EStG § 7h Abs. 1 Satz 1"

/-- Verdict from the three § 7h Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (inDesignatedArea modernisationOrRepairMeasures createsNewBuilding : Bool) :
    StatutoryVerdict :=
  if inDesignatedArea then
    (if modernisationOrRepairMeasures && !createsNewBuilding
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS7h.Export
