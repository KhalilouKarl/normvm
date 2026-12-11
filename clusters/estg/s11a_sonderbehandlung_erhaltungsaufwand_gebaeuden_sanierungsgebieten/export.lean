import NormVM.DeonticCore

-- Public verified interface for the EStG § 11a Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS11a.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s11a_sonderbehandlung_erhaltungsaufwand_gebaeuden_sanierungsgebieten"
def statutoryCitation : String := "EStG § 11a Abs. 1 Satz 1"

/-- Verdict from the three § 11a Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (unfundedMaintenanceCost measure177Baugb buildingInDesignatedArea : Bool) :
    StatutoryVerdict :=
  if unfundedMaintenanceCost then
    (if measure177Baugb && buildingInDesignatedArea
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

end NormVM.Clusters.EstgS11a.Export
