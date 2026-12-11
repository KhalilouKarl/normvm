import NormVM.DeonticCore

-- ZPO § 494a Abs. 1 (Anordnung der Klageerhebung bei nicht anhängigem Rechtsstreit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS494a

open NormVM.DeonticCore

/-- Conditions of ZPO § 494a Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section494aFacts where
  /-- Trigger: ein Rechtsstreit ist nicht anhängig. -/
  rechtsstreitNichtAnhaengig : Bool
  /-- Die Beweiserhebung ist beendet. -/
  beweiserhebungBeendet : Bool
  /-- Das Gericht handelt auf Antrag. -/
  aufAntrag : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when a legal dispute is pending; Holds only when the
    taking of evidence has ended and the court acts upon an application; otherwise Negated. -/
def section494aVerdict (f : Section494aFacts) : StatutoryVerdict :=
  if f.rechtsstreitNichtAnhaengig then
    (if f.beweiserhebungBeendet && f.aufAntrag then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Pending legal dispute: § 494a Abs. 1 is not engaged. -/
def factsSilent : Section494aFacts :=
  { rechtsstreitNichtAnhaengig := false, beweiserhebungBeendet := false, aufAntrag := false }

/-- No legal dispute pending, evidence taken, application made (all conditions met). -/
def factsHolds : Section494aFacts :=
  { rechtsstreitNichtAnhaengig := true, beweiserhebungBeendet := true, aufAntrag := true }

/-- Same as factsHolds, but no application is made. -/
def factsNoAntrag : Section494aFacts :=
  { rechtsstreitNichtAnhaengig := true, beweiserhebungBeendet := true, aufAntrag := false }

/-- Same as factsHolds, but the taking of evidence has not ended. -/
def factsBeweisOffen : Section494aFacts :=
  { rechtsstreitNichtAnhaengig := true, beweiserhebungBeendet := false, aufAntrag := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section494aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section494aVerdict factsNoAntrag = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section494aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section494aVerdict factsHolds = StatutoryVerdict.holds ∧
    section494aVerdict factsNoAntrag = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1 to hold. -/
theorem holds_requires_all_elements (f : Section494aFacts)
    (h : section494aVerdict f = StatutoryVerdict.holds) :
    f.rechtsstreitNichtAnhaengig = true ∧ f.beweiserhebungBeendet = true ∧
    f.aufAntrag = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the legal dispute is pending. -/
theorem silent_requires_pending_dispute (f : Section494aFacts)
    (h : section494aVerdict f = StatutoryVerdict.silent) :
    f.rechtsstreitNichtAnhaengig = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS494a
