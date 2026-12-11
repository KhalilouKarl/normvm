import NormVM.DeonticCore

-- SGG § 86b Abs. 1 Satz 1 Nr. 1 bis 3 (gerichtliche Anordnung oder Wiederherstellung
-- der sofortigen Vollziehung bzw. der aufschiebenden Wirkung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SggS86b

open NormVM.DeonticCore

/-- The three conditions of SGG § 86b Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section86bFacts where
  /-- E1: Fall der Nummern 1 bis 3 des Abs. 1 Satz 1. -/
  caseNr1To3 : Bool
  /-- E2: Antrag gestellt. -/
  applicationFiled : Bool
  /-- E3: Gericht der Hauptsache. -/
  mainProceedingsCourt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no case of Nos. 1 to 3 is present;
    Holds only when the application and the court of the main proceedings are also present;
    otherwise Negated. -/
def section86bVerdict (f : Section86bFacts) : StatutoryVerdict :=
  if f.caseNr1To3 then
    (if f.applicationFiled && f.mainProceedingsCourt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No case of Nos. 1 to 3: Abs. 1 is not engaged. -/
def factsSilent : Section86bFacts :=
  { caseNr1To3 := false, applicationFiled := false, mainProceedingsCourt := false }

/-- A case of Nos. 1 to 3 without an application. -/
def factsNegated : Section86bFacts :=
  { caseNr1To3 := true, applicationFiled := false, mainProceedingsCourt := true }

/-- A case of Nos. 1 to 3 with an application before the court of the main proceedings. -/
def factsHolds : Section86bFacts :=
  { caseNr1To3 := true, applicationFiled := true, mainProceedingsCourt := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section86bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the case is present but no application has been made. -/
theorem negated_witness : section86bVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section86bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: setting the application element from false to true
    flips Negated to Holds, with all other elements unchanged. -/
theorem boundary_witness :
    section86bVerdict factsNegated = StatutoryVerdict.negated ∧
    section86bVerdict factsHolds = StatutoryVerdict.holds ∧
    factsNegated.applicationFiled = false ∧
    factsHolds.applicationFiled = true ∧
    factsNegated.caseNr1To3 = factsHolds.caseNr1To3 ∧
    factsNegated.mainProceedingsCourt = factsHolds.mainProceedingsCourt := by
  decide

/-- Holds forces every element of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section86bFacts)
    (h : section86bVerdict f = StatutoryVerdict.holds) :
    f.caseNr1To3 = true ∧ f.applicationFiled = true ∧ f.mainProceedingsCourt = true := by
  cases f with
  | mk c a m =>
    cases c <;> cases a <;> cases m <;> revert h <;> decide

/-- Silent is reached only when no case of Nos. 1 to 3 is present. -/
theorem silent_requires_no_case (f : Section86bFacts)
    (h : section86bVerdict f = StatutoryVerdict.silent) :
    f.caseNr1To3 = false := by
  cases f with
  | mk c a m =>
    cases c <;> cases a <;> cases m <;> revert h <;> decide

end NormVM.Clusters.SggS86b
