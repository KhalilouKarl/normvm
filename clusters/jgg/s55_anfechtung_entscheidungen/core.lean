import NormVM.DeonticCore

-- JGG § 55 Abs. 1 (Anfechtungsausschluss bei Erziehungsmaßregeln und Zuchtmitteln): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.JggS55

open NormVM.DeonticCore

/-- The three condition elements of JGG § 55 Abs. 1 as Boolean facts about one case. -/
structure Jgg55Facts where
  /-- Trigger: eine Entscheidung, in der lediglich Erziehungsmaßregeln oder Zuchtmittel angeordnet
      oder die Auswahl und Anordnung von Erziehungsmaßregeln dem Familiengericht überlassen sind. -/
  nurMassregelnOderZuchtmittel : Bool
  /-- Die Anfechtung stützt sich auf den Umfang der Maßnahmen, darauf, dass andere oder weitere
      Erziehungsmaßregeln oder Zuchtmittel hätten angeordnet werden sollen, oder darauf, dass
      Auswahl und Anordnung dem Familiengericht überlassen worden sind. -/
  anfechtungUmfangOderAndere : Bool
  /-- Ausnahme (Satz 2): der Richter hat angeordnet, Hilfe zur Erziehung nach § 12 Nr. 2 in
      Anspruch zu nehmen. -/
  richterHilfeZurErziehung : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds when the contest rests on the
    listed grounds and the exception does not apply; otherwise Negated. -/
def jgg55Verdict (f : Jgg55Facts) : StatutoryVerdict :=
  if f.nurMassregelnOderZuchtmittel then
    (if f.anfechtungUmfangOderAndere && !f.richterHilfeZurErziehung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No qualifying decision: the rule is not engaged. -/
def factsSilent : Jgg55Facts :=
  { nurMassregelnOderZuchtmittel := false, anfechtungUmfangOderAndere := false,
    richterHilfeZurErziehung := false }

/-- Qualifying decision, but the contest rests on other grounds: the bar does not apply. -/
def factsOtherGrounds : Jgg55Facts :=
  { nurMassregelnOderZuchtmittel := true, anfechtungUmfangOderAndere := false,
    richterHilfeZurErziehung := false }

/-- Qualifying decision, contest on the listed grounds, no exception: all conditions met. -/
def factsHolds : Jgg55Facts :=
  { nurMassregelnOderZuchtmittel := true, anfechtungUmfangOderAndere := true,
    richterHilfeZurErziehung := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : jgg55Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: contest on other grounds. -/
theorem negated_witness : jgg55Verdict factsOtherGrounds = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all conditions met. -/
theorem holds_witness : jgg55Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: setting only the exception element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    jgg55Verdict factsHolds = StatutoryVerdict.holds ∧
    jgg55Verdict { factsHolds with richterHilfeZurErziehung := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the contest ground, and rules out the exception. -/
theorem holds_requires_all_elements (f : Jgg55Facts)
    (h : jgg55Verdict f = StatutoryVerdict.holds) :
    f.nurMassregelnOderZuchtmittel = true ∧ f.anfechtungUmfangOderAndere = true ∧
    f.richterHilfeZurErziehung = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.JggS55
