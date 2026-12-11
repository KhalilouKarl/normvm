import NormVM.DeonticCore

-- UmwRG § 6 Abs. 1 Satz 2 und Satz 4: Zulassung verspäteten Vorbringens.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.UmwrgS6

open NormVM.DeonticCore

/-- The three elements of the modelled rule as Boolean facts about one submission. -/
structure Section6Facts where
  /-- Trigger: Erklärungen oder Beweismittel werden erst nach Ablauf der Frist vorgebracht. -/
  submittedAfterDeadline : Bool
  /-- Verspätung ist genügend entschuldigt. -/
  delaySufficientlyExcused : Bool
  /-- Sachverhalt ist mit geringem Aufwand ohne Mitwirkung des Klägers zu ermitteln. -/
  factFindingLowEffort : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the submission is not after the period;
    Holds when neither the excuse nor the low-effort exception applies; otherwise Negated. -/
def section6Verdict (f : Section6Facts) : StatutoryVerdict :=
  if f.submittedAfterDeadline then
    (if f.delaySufficientlyExcused || f.factFindingLowEffort
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Submission within the period: the rule is not engaged. -/
def factsSilent : Section6Facts :=
  { submittedAfterDeadline := false, delaySufficientlyExcused := false,
    factFindingLowEffort := false }

/-- Late submission, no excuse, no low-effort exception (Holds). -/
def factsLate : Section6Facts :=
  { submittedAfterDeadline := true, delaySufficientlyExcused := false,
    factFindingLowEffort := false }

/-- Late submission with a sufficient excuse (Negated). -/
def factsExcused : Section6Facts :=
  { submittedAfterDeadline := true, delaySufficientlyExcused := true,
    factFindingLowEffort := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an excused late submission is admitted. -/
theorem negated_witness : section6Verdict factsExcused = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an unexcused late submission without low-effort exception. -/
theorem holds_witness : section6Verdict factsLate = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the excuse element moves Holds to Negated. -/
theorem boundary_witness :
    factsLate.delaySufficientlyExcused = false ∧
    factsExcused.delaySufficientlyExcused = true ∧
    factsLate.submittedAfterDeadline = factsExcused.submittedAfterDeadline ∧
    factsLate.factFindingLowEffort = factsExcused.factFindingLowEffort ∧
    section6Verdict factsLate = StatutoryVerdict.holds ∧
    section6Verdict factsExcused = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of both exceptions. -/
theorem holds_requires_each (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.holds) :
    f.submittedAfterDeadline = true ∧ f.delaySufficientlyExcused = false ∧
    f.factFindingLowEffort = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Section6Facts)
    (h : section6Verdict f = StatutoryVerdict.silent) :
    f.submittedAfterDeadline = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.UmwrgS6
