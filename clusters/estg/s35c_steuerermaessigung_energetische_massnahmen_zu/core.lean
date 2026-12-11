import NormVM.DeonticCore

-- EStG § 35c Abs. 1 (Steuerermäßigung für energetische Maßnahmen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS35c

open NormVM.DeonticCore

/-- Conditions of EStG § 35c Abs. 1 as Boolean facts about one energetic measure. -/
structure Section35cFacts where
  /-- Trigger: die Maßnahme ist eine energetische Maßnahme nach Satz 3 Nr. 1 bis 8. -/
  energeticMeasureListed : Bool
  /-- Satz 1: das Gebäude liegt in der EU oder dem EWR. -/
  buildingEuEeaLocated : Bool
  /-- Satz 1: eigenes, zu eigenen Wohnzwecken genutztes Gebäude. -/
  buildingOwnedResidentialUse : Bool
  /-- Satz 2: das Gebäude ist bei Durchführung der Maßnahme älter als zehn Jahre. -/
  buildingOlderThanTenYears : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the measure is not a listed energetic measure;
    Holds only when every condition of Abs. 1 holds; otherwise Negated. -/
def section35cVerdict (f : Section35cFacts) : StatutoryVerdict :=
  if f.energeticMeasureListed then
    (if f.buildingEuEeaLocated && f.buildingOwnedResidentialUse && f.buildingOlderThanTenYears
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No listed energetic measure: § 35c Abs. 1 is not engaged. -/
def factsSilent : Section35cFacts :=
  { energeticMeasureListed := false, buildingEuEeaLocated := false,
    buildingOwnedResidentialUse := false, buildingOlderThanTenYears := false }

/-- Listed measure on an owner-occupied building in the EU or EWR, older than ten years. -/
def factsHolds : Section35cFacts :=
  { energeticMeasureListed := true, buildingEuEeaLocated := true,
    buildingOwnedResidentialUse := true, buildingOlderThanTenYears := true }

/-- Same measure, but the building is not older than ten years. -/
def factsTooNew : Section35cFacts :=
  { energeticMeasureListed := true, buildingEuEeaLocated := true,
    buildingOwnedResidentialUse := true, buildingOlderThanTenYears := false }

/-- Listed measure, several conditions failing (building outside EU/EWR, not own residential use). -/
def factsMultiFail : Section35cFacts :=
  { energeticMeasureListed := true, buildingEuEeaLocated := false,
    buildingOwnedResidentialUse := false, buildingOlderThanTenYears := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section35cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section35cVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section35cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the ten-year threshold of Satz 2. The same measure on a building older than ten
    years gives Holds; with the building not older than ten years it gives Negated. Only
    `buildingOlderThanTenYears` differs. -/
theorem boundary_witness :
    section35cVerdict factsHolds = StatutoryVerdict.holds ∧
    section35cVerdict factsTooNew = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the listed trigger. -/
theorem holds_requires_all_elements (f : Section35cFacts)
    (h : section35cVerdict f = StatutoryVerdict.holds) :
    f.energeticMeasureListed = true ∧ f.buildingEuEeaLocated = true ∧
    f.buildingOwnedResidentialUse = true ∧ f.buildingOlderThanTenYears = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the measure is not a listed energetic measure. -/
theorem silent_requires_no_listed_measure (f : Section35cFacts)
    (h : section35cVerdict f = StatutoryVerdict.silent) :
    f.energeticMeasureListed = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.EstgS35c
