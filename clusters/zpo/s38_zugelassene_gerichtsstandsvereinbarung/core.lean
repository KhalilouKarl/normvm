import NormVM.DeonticCore

-- ZPO § 38 Abs. 2 (Zuständigkeitsvereinbarung ohne inländischen allgemeinen Gerichtsstand):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.ZpoS38

open NormVM.DeonticCore

/-- Conditions of ZPO § 38 Abs. 2 Satz 1 to Satz 3 as Boolean facts about one agreement. -/
structure Section38Facts where
  /-- Trigger: mindestens eine Vertragspartei hat keinen allgemeinen Gerichtsstand im Inland. -/
  partyWithoutDomesticVenue : Bool
  /-- Satz 2: schriftlich abgeschlossen oder, falls mündlich, schriftlich bestätigt. -/
  agreementWritten : Bool
  /-- Satz 3: bei inländischem allgemeinem Gerichtsstand einer Partei ist das gewählte Gericht
      ein Gericht dieser Partei oder ein Gericht mit begründetem besonderem Gerichtsstand. -/
  courtRestrictionMet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds only when the written form and
    the court restriction both hold; otherwise Negated. -/
def section38Verdict (f : Section38Facts) : StatutoryVerdict :=
  if f.partyWithoutDomesticVenue then
    (if f.agreementWritten && f.courtRestrictionMet then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: every party has a domestic general place of jurisdiction, Abs. 2 not engaged. -/
def factsSilent : Section38Facts :=
  { partyWithoutDomesticVenue := false, agreementWritten := false, courtRestrictionMet := false }

/-- Trigger present, written form and court restriction met. -/
def factsHolds : Section38Facts :=
  { partyWithoutDomesticVenue := true, agreementWritten := true, courtRestrictionMet := true }

/-- Same as factsHolds, but the chosen court is outside the Satz 3 restriction. -/
def factsCourtMismatch : Section38Facts :=
  { partyWithoutDomesticVenue := true, agreementWritten := true, courtRestrictionMet := false }

/-- Trigger present, neither written form nor court restriction met. -/
def factsMultiFail : Section38Facts :=
  { partyWithoutDomesticVenue := true, agreementWritten := false, courtRestrictionMet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section38Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section38Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section38Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 3 court restriction from met to unmet turns Holds into Negated. -/
theorem boundary_witness :
    section38Verdict factsHolds = StatutoryVerdict.holds ∧
    section38Verdict factsCourtMismatch = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the written form and the court restriction. -/
theorem holds_requires_all_elements (f : Section38Facts)
    (h : section38Verdict f = StatutoryVerdict.holds) :
    f.partyWithoutDomesticVenue = true ∧ f.agreementWritten = true ∧
    f.courtRestrictionMet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger (f : Section38Facts)
    (h : section38Verdict f = StatutoryVerdict.silent) :
    f.partyWithoutDomesticVenue = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS38
