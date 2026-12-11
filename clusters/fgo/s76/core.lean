import NormVM.DeonticCore

-- FGO § 76 Abs. 3 Satz 1: power to reject late statements and evidence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS76

open NormVM.DeonticCore

/-- The three conditions of § 76 Abs. 3 Satz 1 as Boolean facts about one submission. -/
structure Section76Facts where
  /-- Erklärungen oder Beweismittel werden erst nach Ablauf der Frist vorgebracht. -/
  lateSubmission : Bool
  /-- Die Frist wurde von der Finanzbehörde nach § 364b Abs. 1 AO gesetzt. -/
  deadlineSet : Bool
  /-- Vorbringen im Einspruchsverfahren oder im finanzgerichtlichen Verfahren. -/
  proceedingEinspruchOrFg : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no late submission is present;
    Holds only when all three conditions hold; otherwise Negated. -/
def lateVerdict (f : Section76Facts) : StatutoryVerdict :=
  if f.lateSubmission then
    (if f.deadlineSet && f.proceedingEinspruchOrFg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No late submission: Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section76Facts :=
  { lateSubmission := false, deadlineSet := false, proceedingEinspruchOrFg := false }

/-- Late submission, but the deadline element is false: the consequence is not available. -/
def factsNoDeadline : Section76Facts :=
  { lateSubmission := true, deadlineSet := false, proceedingEinspruchOrFg := true }

/-- Late submission in the objection procedure or tax-court proceedings after a set deadline. -/
def factsHolds : Section76Facts :=
  { lateSubmission := true, deadlineSet := true, proceedingEinspruchOrFg := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : lateVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : lateVerdict factsNoDeadline = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : lateVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the same late submission flips from Negated to Holds
    when the deadline element changes from false to true. -/
theorem boundary_witness :
    lateVerdict factsNoDeadline = StatutoryVerdict.negated ∧
    lateVerdict factsHolds = StatutoryVerdict.holds ∧
    factsNoDeadline.lateSubmission = factsHolds.lateSubmission ∧
    factsNoDeadline.proceedingEinspruchOrFg = factsHolds.proceedingEinspruchOrFg := by
  decide

/-- Holds forces every element of Abs. 3 Satz 1. -/
theorem holds_requires_all_elements (f : Section76Facts)
    (h : lateVerdict f = StatutoryVerdict.holds) :
    f.lateSubmission = true ∧ f.deadlineSet = true ∧ f.proceedingEinspruchOrFg = true := by
  cases f with
  | mk l d p =>
    cases l <;> cases d <;> cases p <;> revert h <;> decide

/-- Silent is reached only when no late submission is present. -/
theorem silent_requires_late_submission (f : Section76Facts)
    (h : lateVerdict f = StatutoryVerdict.silent) :
    f.lateSubmission = false := by
  cases f with
  | mk l d p =>
    cases l <;> cases d <;> cases p <;> revert h <;> decide

end NormVM.Clusters.FgoS76
