import NormVM.DeonticCore

-- VwGO § 87b Abs. 3 (Zurückweisung verspäteten Vorbringens): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS87b

open NormVM.DeonticCore

/-- Conditions of VwGO § 87b Abs. 3 as Boolean facts about one late submission. -/
structure Section87bFacts where
  /-- Trigger: Erklärungen oder Beweismittel werden erst nach Ablauf einer nach Abs. 1 oder 2
      gesetzten Frist vorgebracht. -/
  lateSubmissionAfterDeadline : Bool
  /-- Abs. 3 Nr. 1: die Zulassung würde die Erledigung des Rechtsstreits verzögern. -/
  admissionDelaysProceedings : Bool
  /-- Abs. 3 Nr. 2: der Beteiligte entschuldigt die Verspätung nicht genügend. -/
  delayNotSufficientlyExcused : Bool
  /-- Abs. 3 Nr. 3: der Beteiligte ist über die Folgen einer Fristversäumung belehrt worden. -/
  warnedAboutConsequences : Bool
  /-- Abs. 3 Satz 3: Ausnahme, der Sachverhalt ist mit geringem Aufwand auch ohne Mitwirkung
      des Beteiligten zu ermitteln. -/
  factsEstablishableWithoutCooperation : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no late submission after a deadline is present;
    Holds only when all of Abs. 3 Nr. 1 to 3 hold and the Satz 3 exception is absent;
    otherwise Negated. -/
def section87bVerdict (f : Section87bFacts) : StatutoryVerdict :=
  if f.lateSubmissionAfterDeadline then
    (if f.admissionDelaysProceedings && f.delayNotSufficientlyExcused
        && f.warnedAboutConsequences && !f.factsEstablishableWithoutCooperation
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No late submission after a deadline: § 87b Abs. 3 is not engaged. -/
def factsSilent : Section87bFacts :=
  { lateSubmissionAfterDeadline := false, admissionDelaysProceedings := false,
    delayNotSufficientlyExcused := false, warnedAboutConsequences := false,
    factsEstablishableWithoutCooperation := false }

/-- Late submission, admission would delay, delay not excused, participant warned,
    facts not establishable with little effort without cooperation (all conditions met). -/
def factsHolds : Section87bFacts :=
  { lateSubmissionAfterDeadline := true, admissionDelaysProceedings := true,
    delayNotSufficientlyExcused := true, warnedAboutConsequences := true,
    factsEstablishableWithoutCooperation := false }

/-- Same as factsHolds, but the Satz 3 exception applies. -/
def factsExcluded : Section87bFacts :=
  { lateSubmissionAfterDeadline := true, admissionDelaysProceedings := true,
    delayNotSufficientlyExcused := true, warnedAboutConsequences := true,
    factsEstablishableWithoutCooperation := true }

/-- Late submission with several conditions failing (delay not shown, excuse sufficient,
    no warning), exception present. -/
def factsMultiFail : Section87bFacts :=
  { lateSubmissionAfterDeadline := true, admissionDelaysProceedings := false,
    delayNotSufficientlyExcused := false, warnedAboutConsequences := false,
    factsEstablishableWithoutCooperation := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section87bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section87bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section87bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 3 exception from absent to present turns Holds into
    Negated. -/
theorem boundary_witness :
    section87bVerdict factsHolds = StatutoryVerdict.holds ∧
    section87bVerdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 3 and the absence of the Satz 3 exception. -/
theorem holds_requires_all_elements (f : Section87bFacts)
    (h : section87bVerdict f = StatutoryVerdict.holds) :
    f.lateSubmissionAfterDeadline = true ∧ f.admissionDelaysProceedings = true ∧
    f.delayNotSufficientlyExcused = true ∧ f.warnedAboutConsequences = true ∧
    f.factsEstablishableWithoutCooperation = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no late submission after a deadline is present. -/
theorem silent_requires_late_submission (f : Section87bFacts)
    (h : section87bVerdict f = StatutoryVerdict.silent) :
    f.lateSubmissionAfterDeadline = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwgoS87b
