import NormVM.DeonticCore

-- ZPO § 29a Abs. 1 and Abs. 2 (ausschließlicher Gerichtsstand bei Miet- oder Pachträumen): conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS29a

open NormVM.DeonticCore

/-- Conditions of ZPO § 29a Abs. 1 and Abs. 2 as Boolean facts about one dispute. -/
structure Section29aFacts where
  /-- Trigger: Streitigkeit über Ansprüche aus Miet- oder Pachtverhältnissen über Räume oder über das Bestehen solcher Verhältnisse. -/
  rentalDisputeOverRooms : Bool
  /-- Abs. 1: die Räume befinden sich im Bezirk des Gerichts. -/
  roomsInCourtDistrict : Bool
  /-- Abs. 2: Wohnraum der in § 549 Abs. 2 Nr. 1 bis 3 BGB genannten Art (Absatz 1 ist nicht anzuwenden). -/
  excludedResidential549 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no rental or lease dispute over rooms is present, or when
    Abs. 2 excludes the application of Abs. 1 (residential space under § 549 Abs. 2 Nr. 1 bis 3 BGB);
    otherwise Holds when the rooms are in the court's district and Negated when they are not. -/
def section29aVerdict (f : Section29aFacts) : StatutoryVerdict :=
  if f.rentalDisputeOverRooms && !f.excludedResidential549 then
    (if f.roomsInCourtDistrict
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No rental or lease dispute over rooms: § 29a is not engaged. -/
def factsSilent : Section29aFacts :=
  { rentalDisputeOverRooms := false, roomsInCourtDistrict := false, excludedResidential549 := false }

/-- Rental dispute over rooms, rooms in the court's district, no residential exclusion. -/
def factsHolds : Section29aFacts :=
  { rentalDisputeOverRooms := true, roomsInCourtDistrict := true, excludedResidential549 := false }

/-- Same as factsHolds, but the Abs. 2 residential exclusion applies. -/
def factsExcluded : Section29aFacts :=
  { rentalDisputeOverRooms := true, roomsInCourtDistrict := true, excludedResidential549 := true }

/-- Rental dispute over rooms, no residential exclusion, rooms outside the court's district. -/
def factsOutsideDistrict : Section29aFacts :=
  { rentalDisputeOverRooms := true, roomsInCourtDistrict := false, excludedResidential549 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section29aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section29aVerdict factsOutsideDistrict = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section29aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Abs. 2 witness: the residential exclusion means Abs. 1 is not applied, so the verdict is Silent. -/
theorem excluded_silent_witness : section29aVerdict factsExcluded = StatutoryVerdict.silent := by
  decide

/-- Boundary: flipping only the Abs. 2 residential exclusion from absent to present
    turns Holds into Silent (Abs. 1 is not applied). -/
theorem boundary_witness :
    section29aVerdict factsHolds = StatutoryVerdict.holds ∧
    section29aVerdict factsExcluded = StatutoryVerdict.silent := by
  decide

/-- Holds forces the trigger, the court-district condition and the absence of the exclusion. -/
theorem holds_requires_all_elements (f : Section29aFacts)
    (h : section29aVerdict f = StatutoryVerdict.holds) :
    f.rentalDisputeOverRooms = true ∧ f.roomsInCourtDistrict = true ∧
    f.excludedResidential549 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Negated is reached only for an engaged dispute (no exclusion) with the rooms outside the district. -/
theorem negated_requires_outside_district (f : Section29aFacts)
    (h : section29aVerdict f = StatutoryVerdict.negated) :
    f.rentalDisputeOverRooms = true ∧ f.excludedResidential549 = false ∧
    f.roomsInCourtDistrict = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no rental or lease dispute over rooms is present
    or the Abs. 2 residential exclusion applies. -/
theorem silent_requires_no_dispute_or_exclusion (f : Section29aFacts)
    (h : section29aVerdict f = StatutoryVerdict.silent) :
    f.rentalDisputeOverRooms = false ∨ f.excludedResidential549 = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS29a
