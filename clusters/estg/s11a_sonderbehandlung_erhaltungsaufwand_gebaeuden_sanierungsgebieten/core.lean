import NormVM.DeonticCore

-- EStG § 11a Abs. 1 Satz 1 (Verteilung von nicht gedeckten Erhaltungsaufwendungen):
-- formal conditions only. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.EstgS11a

open NormVM.DeonticCore

/-- Conditions of EStG § 11a Abs. 1 Satz 1 as Boolean facts about one expenditure. -/
structure Section11aFacts where
  /-- Trigger: nicht durch Zuschüsse aus Sanierungs- oder Entwicklungsförderungsmitteln gedeckter Erhaltungsaufwand. -/
  unfundedMaintenanceCost : Bool
  /-- Maßnahmen im Sinne des § 177 des Baugesetzbuchs. -/
  measure177Baugb : Bool
  /-- Gebäude im Inland belegen, in einem förmlich festgelegten Sanierungsgebiet oder städtebaulichen Entwicklungsbereich. -/
  buildingInDesignatedArea : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the expenditure is fully covered by subsidies;
    Holds only when the measure and the building conditions are also met;
    otherwise Negated. -/
def section11aVerdict (f : Section11aFacts) : StatutoryVerdict :=
  if f.unfundedMaintenanceCost then
    (if f.measure177Baugb && f.buildingInDesignatedArea
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No unfunded maintenance expenditure: § 11a Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section11aFacts :=
  { unfundedMaintenanceCost := false, measure177Baugb := false, buildingInDesignatedArea := false }

/-- Unfunded expenditure for § 177 BauGB measures on a building in a designated area: all conditions met. -/
def factsHolds : Section11aFacts :=
  { unfundedMaintenanceCost := true, measure177Baugb := true, buildingInDesignatedArea := true }

/-- Same as factsHolds, but the measure is not one within the meaning of § 177 BauGB. -/
def factsNoMeasure : Section11aFacts :=
  { unfundedMaintenanceCost := true, measure177Baugb := false, buildingInDesignatedArea := true }

/-- Unfunded expenditure, but neither the measure condition nor the area condition is met. -/
def factsMultiFail : Section11aFacts :=
  { unfundedMaintenanceCost := true, measure177Baugb := false, buildingInDesignatedArea := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section11aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section11aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section11aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the § 177 BauGB measure condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section11aVerdict factsHolds = StatutoryVerdict.holds ∧
    section11aVerdict factsNoMeasure = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section11aFacts)
    (h : section11aVerdict f = StatutoryVerdict.holds) :
    f.unfundedMaintenanceCost = true ∧ f.measure177Baugb = true ∧
    f.buildingInDesignatedArea = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no unfunded maintenance expenditure is present. -/
theorem silent_requires_no_unfunded (f : Section11aFacts)
    (h : section11aVerdict f = StatutoryVerdict.silent) :
    f.unfundedMaintenanceCost = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS11a
