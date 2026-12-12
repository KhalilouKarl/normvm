import NormVM.DeonticCore

-- EStG § 7h Abs. 1 Satz 1 (erhöhte Absetzungen bei Gebäuden in Sanierungsgebieten):
-- formal conditions as Boolean facts. Scientific research artifact.
-- Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS7h

open NormVM.DeonticCore

/-- Conditions of EStG § 7h Abs. 1 Satz 1, with the exception of Abs. 1a Satz 1, as Boolean facts. -/
structure Section7hFacts where
  /-- Trigger: Gebäude im Inland in förmlich festgelegtem Sanierungsgebiet oder städtebaulichem Entwicklungsbereich. -/
  inDesignatedArea : Bool
  /-- Herstellungskosten betreffen Modernisierungs- oder Instandsetzungsmaßnahmen im Sinne des § 177 BauGB. -/
  modernisationOrRepairMeasures : Bool
  /-- Abs. 1a Satz 1: Maßnahmen führen zur Herstellung eines neuen Gebäudes (Ausnahme). -/
  createsNewBuilding : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the building is not in a designated area;
    Holds only when the measures are modernisation or repair measures and do not create a new building;
    otherwise Negated. -/
def section7hVerdict (f : Section7hFacts) : StatutoryVerdict :=
  if f.inDesignatedArea then
    (if f.modernisationOrRepairMeasures && !f.createsNewBuilding
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No designated area: § 7h Abs. 1 is not engaged. -/
def factsSilent : Section7hFacts :=
  { inDesignatedArea := false, modernisationOrRepairMeasures := false, createsNewBuilding := false }

/-- Building in a designated area, modernisation or repair measures, no new building (all conditions met). -/
def factsHolds : Section7hFacts :=
  { inDesignatedArea := true, modernisationOrRepairMeasures := true, createsNewBuilding := false }

/-- Same as factsHolds, but the measures lead to a new building (Abs. 1a Satz 1). -/
def factsNewBuilding : Section7hFacts :=
  { inDesignatedArea := true, modernisationOrRepairMeasures := true, createsNewBuilding := true }

/-- Building in a designated area, measures that are neither modernisation nor repair, and a new building. -/
def factsMultiFail : Section7hFacts :=
  { inDesignatedArea := true, modernisationOrRepairMeasures := false, createsNewBuilding := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section7hVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section7hVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section7hVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 1a Satz 1 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section7hVerdict factsHolds = StatutoryVerdict.holds ∧
    section7hVerdict factsNewBuilding = StatutoryVerdict.negated := by
  decide

/-- Holds forces the designated area, the modernisation or repair measures, and the absence of a new building. -/
theorem holds_requires_all_elements (f : Section7hFacts)
    (h : section7hVerdict f = StatutoryVerdict.holds) :
    f.inDesignatedArea = true ∧ f.modernisationOrRepairMeasures = true ∧
    f.createsNewBuilding = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the building is not in a designated area. -/
theorem silent_requires_no_area (f : Section7hFacts)
    (h : section7hVerdict f = StatutoryVerdict.silent) :
    f.inDesignatedArea = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS7h
