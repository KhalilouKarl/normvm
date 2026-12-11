import NormVM.DeonticCore

-- VwGO § 128a Abs. 1 (Zulassung verspäteten Vorbringens im Berufungsverfahren): admission conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS128a

open NormVM.DeonticCore

/-- Conditions of VwGO § 128a Abs. 1 as Boolean facts about one late submission. -/
structure Section128aFacts where
  /-- Trigger: neue Erklärungen oder Beweismittel sind im ersten Rechtszug entgegen einer Frist nicht vorgebracht worden. -/
  lateNewSubmission : Bool
  /-- Satz 1, first alternative: Zulassung verzögert die Erledigung nach freier Überzeugung nicht. -/
  noDelayByAdmission : Bool
  /-- Satz 1, second alternative: der Beteiligte entschuldigt die Verspätung genügend. -/
  delayExcused : Bool
  /-- Satz 3, first alternative: keine Belehrung nach § 87b Abs. 3 Nr. 3. -/
  notInstructedOnConsequences : Bool
  /-- Satz 3, second alternative: Sachverhalt mit geringem Aufwand ohne Mitwirkung ermittelbar. -/
  littleEffortEstablishment : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no late submission is withheld; Holds when at least one
    admission alternative holds; otherwise Negated. -/
def section128aVerdict (f : Section128aFacts) : StatutoryVerdict :=
  if f.lateNewSubmission then
    (if f.noDelayByAdmission || f.delayExcused || f.notInstructedOnConsequences
        || f.littleEffortEstablishment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No late submission withheld by a set deadline: § 128a Abs. 1 is not engaged. -/
def factsSilent : Section128aFacts :=
  { lateNewSubmission := false, noDelayByAdmission := false, delayExcused := false,
    notInstructedOnConsequences := false, littleEffortEstablishment := false }

/-- Late submission; admitting it would not delay the proceedings (Holds vector). -/
def factsHolds : Section128aFacts :=
  { lateNewSubmission := true, noDelayByAdmission := true, delayExcused := false,
    notInstructedOnConsequences := false, littleEffortEstablishment := false }

/-- Late submission; no alternative of Satz 1 or Satz 3 holds. -/
def factsNegated : Section128aFacts :=
  { lateNewSubmission := true, noDelayByAdmission := false, delayExcused := false,
    notInstructedOnConsequences := false, littleEffortEstablishment := false }

/-- Late submission; only the sufficient excuse of the delay holds. -/
def factsExcused : Section128aFacts :=
  { lateNewSubmission := true, noDelayByAdmission := false, delayExcused := true,
    notInstructedOnConsequences := false, littleEffortEstablishment := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section128aVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section128aVerdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section128aVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the sufficient excuse from absent to present turns Negated into Holds. -/
theorem boundary_witness :
    section128aVerdict factsNegated = StatutoryVerdict.negated ∧
    section128aVerdict factsExcused = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one of the four admission alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section128aFacts)
    (h : section128aVerdict f = StatutoryVerdict.holds) :
    f.lateNewSubmission = true ∧
    (f.noDelayByAdmission || f.delayExcused || f.notInstructedOnConsequences
      || f.littleEffortEstablishment) = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwgoS128a
