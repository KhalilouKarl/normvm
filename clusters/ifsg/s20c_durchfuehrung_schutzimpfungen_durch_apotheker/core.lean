import NormVM.DeonticCore

-- IfSG § 20c Abs. 1 Satz 1 (Schutzimpfungen durch Apotheker): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.IfsgS20c

open NormVM.DeonticCore

/-- Conditions of IfSG § 20c Abs. 1 Satz 1 as Boolean facts about one vaccination. -/
structure Section20cFacts where
  /-- Trigger: ein Apotheker führt Schutzimpfungen durch. -/
  vaccinationByPharmacist : Bool
  /-- Satz 1: die Impfstoffe sind keine Lebendimpfstoffe. -/
  nonLiveVaccine : Bool
  /-- Satz 1 Nummer 1: hierfür ärztlich geschult, Teilnahme bestätigt. -/
  trainedByPhysician : Bool
  /-- Satz 1 Nummer 2: für eine öffentliche Apotheke, zu deren Personal sie gehören. -/
  publicPharmacyStaff : Bool
  /-- Satz 1 Nummer 3: die Person hat das 18. Lebensjahr vollendet. -/
  personAdult : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no pharmacist performs the vaccination;
    Holds only when every condition of Satz 1 holds; otherwise Negated. -/
def section20cVerdict (f : Section20cFacts) : StatutoryVerdict :=
  if f.vaccinationByPharmacist then
    (if f.nonLiveVaccine && f.trainedByPhysician && f.publicPharmacyStaff && f.personAdult
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No pharmacist vaccination: § 20c Abs. 1 Satz 1 is not engaged. -/
def factsSilent : Section20cFacts :=
  { vaccinationByPharmacist := false, nonLiveVaccine := false, trainedByPhysician := false,
    publicPharmacyStaff := false, personAdult := false }

/-- Pharmacist vaccination with a non-live vaccine, training confirmed, public pharmacy staff
    and a person who has completed the 18th year: all conditions met. -/
def factsHolds : Section20cFacts :=
  { vaccinationByPharmacist := true, nonLiveVaccine := true, trainedByPhysician := true,
    publicPharmacyStaff := true, personAdult := true }

/-- Pharmacist vaccination in which several conditions fail. -/
def factsMultiFail : Section20cFacts :=
  { vaccinationByPharmacist := true, nonLiveVaccine := false, trainedByPhysician := false,
    publicPharmacyStaff := false, personAdult := false }

/-- Same as factsHolds, but the person has not completed the 18th year. -/
def factsMinor : Section20cFacts :=
  { vaccinationByPharmacist := true, nonLiveVaccine := true, trainedByPhysician := true,
    publicPharmacyStaff := true, personAdult := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section20cVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section20cVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section20cVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the age condition from fulfilled to unfulfilled turns Holds into Negated. -/
theorem boundary_witness :
    section20cVerdict factsHolds = StatutoryVerdict.holds ∧
    section20cVerdict factsMinor = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1 and the trigger. -/
theorem holds_requires_all_elements (f : Section20cFacts)
    (h : section20cVerdict f = StatutoryVerdict.holds) :
    f.vaccinationByPharmacist = true ∧ f.nonLiveVaccine = true ∧
    f.trainedByPhysician = true ∧ f.publicPharmacyStaff = true ∧
    f.personAdult = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no pharmacist performs the vaccination. -/
theorem silent_requires_no_pharmacist (f : Section20cFacts)
    (h : section20cVerdict f = StatutoryVerdict.silent) :
    f.vaccinationByPharmacist = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.IfsgS20c
