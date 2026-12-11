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
  /-- Abs. 2: Wohnraum der in § 549 Abs. 2 Nr. 1 bis 3 BGB genannten Art (Ausnahme). -/
  excludedResidential549 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no rental or lease dispute over rooms is present;
    Holds only when the court-district condition holds and the Abs. 2 exception is absent;
    otherwise Negated. -/
def section29aVerdict (f : Section29aFacts) : StatutoryVerdict :=
  if f.rentalDisputeOverRooms then
    (if f.roomsInCourtDistrict && !f.excludedResidential549
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No rental or lease dispute over rooms: § 29a is not engaged. -/
def factsSilent : Section29aFacts :=
  { rentalDisputeOverRooms := false, roomsInCourtDistrict := false, excludedResidential549 := false }

/-- Rental dispute over rooms, rooms in the court's district, no residential exception. -/
def factsHolds : Section29aFacts :=
  { rentalDisputeOverRooms := true, roomsInCourtDistrict := true, excludedResidential549 := false }

/-- Same as factsHolds, but the Abs. 2 residential exception applies. -/
def factsExcluded : Section29aFacts :=
  { rentalDisputeOverRooms := true, roomsInCourtDistrict := true, excludedResidential549 := true }

/-- Rental dispute over rooms with several conditions failing. -/
def factsMultiFail : Section29aFacts :=
  { rentalDisputeOverRooms := true, roomsInCourtDistrict := false, excludedResidential549 := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section29aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section29aVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section29aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Abs. 2 residential exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section29aVerdict factsHolds = StatutoryVerdict.holds ∧
    section29aVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the court-district condition and the absence of the exception. -/
theorem holds_requires_all_elements (f : Section29aFacts)
    (h : section29aVerdict f = StatutoryVerdict.holds) :
    f.rentalDisputeOverRooms = true ∧ f.roomsInCourtDistrict = true ∧
    f.excludedResidential549 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no rental or lease dispute over rooms is present. -/
theorem silent_requires_no_dispute (f : Section29aFacts)
    (h : section29aVerdict f = StatutoryVerdict.silent) :
    f.rentalDisputeOverRooms = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS29a
