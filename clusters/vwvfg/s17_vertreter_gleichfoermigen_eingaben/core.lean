import NormVM.DeonticCore

-- VwVfG § 17 Abs. 1 (Vertreter bei gleichförmigen Eingaben): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS17

open NormVM.DeonticCore

/-- Conditions of VwVfG § 17 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one submission set. -/
structure Section17Facts where
  /-- Trigger: die Anträge und Eingaben sind in einem Verwaltungsverfahren gleichförmige Eingaben
      (auf Unterschriftslisten unterzeichnet oder als vervielfältigte gleichlautende Texte eingereicht). -/
  uniformSubmission : Bool
  /-- Satz 1: von mehr als 50 Personen eingereicht. -/
  moreThan50Persons : Bool
  /-- Satz 1: ein Unterzeichner ist mit Namen, Beruf und Anschrift als Vertreter bezeichnet. -/
  representativeNamed : Bool
  /-- Satz 2: der Vertreter ist eine natürliche Person. -/
  representativeNaturalPerson : Bool
  /-- Satz 1 Ausnahme: soweit der Unterzeichner von ihnen als Bevollmächtigter bestellt worden ist. -/
  appointedAsBevollmaechtigter : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the submissions are not uniform submissions;
    Holds only when every condition holds and the Bevollmächtigter exception is absent;
    otherwise Negated. -/
def section17Verdict (f : Section17Facts) : StatutoryVerdict :=
  if f.uniformSubmission then
    (if f.moreThan50Persons && f.representativeNamed && f.representativeNaturalPerson
        && !f.appointedAsBevollmaechtigter
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No uniform submission: § 17 Abs. 1 is not engaged. -/
def factsSilent : Section17Facts :=
  { uniformSubmission := false, moreThan50Persons := false, representativeNamed := false,
    representativeNaturalPerson := false, appointedAsBevollmaechtigter := false }

/-- Uniform submission by more than 50 persons, a named natural-person representative,
    no Bevollmächtigter exception (all conditions met). -/
def factsHolds : Section17Facts :=
  { uniformSubmission := true, moreThan50Persons := true, representativeNamed := true,
    representativeNaturalPerson := true, appointedAsBevollmaechtigter := false }

/-- Same as factsHolds, but the signatory was appointed as Bevollmächtigter (exception applies). -/
def factsExcepted : Section17Facts :=
  { uniformSubmission := true, moreThan50Persons := true, representativeNamed := true,
    representativeNaturalPerson := true, appointedAsBevollmaechtigter := true }

/-- Uniform submission with several conditions failing (not more than 50 persons,
    no representative named, representative not a natural person). -/
def factsMultiFail : Section17Facts :=
  { uniformSubmission := true, moreThan50Persons := false, representativeNamed := false,
    representativeNaturalPerson := false, appointedAsBevollmaechtigter := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section17Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section17Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Bevollmächtigter exception from absent to present turns Holds
    into Negated. -/
theorem boundary_witness :
    section17Verdict factsHolds = StatutoryVerdict.holds ∧
    section17Verdict factsExcepted = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the absence of the Bevollmächtigter exception. -/
theorem holds_requires_all_elements (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.uniformSubmission = true ∧ f.moreThan50Persons = true ∧
    f.representativeNamed = true ∧ f.representativeNaturalPerson = true ∧
    f.appointedAsBevollmaechtigter = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the submissions are not uniform submissions. -/
theorem silent_requires_no_uniform_submission (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.silent) :
    f.uniformSubmission = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwvfgS17
