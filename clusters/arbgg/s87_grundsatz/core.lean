import NormVM.DeonticCore

-- ArbGG § 87 Abs. 3 Satz 2 (Zurückweisung neuen Vorbringens in der Beschwerdeinstanz).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbggS87

open NormVM.DeonticCore

/-- The three elements of ArbGG § 87 Abs. 3 Satz 2 as Boolean facts about one submission. -/
structure Section87Facts where
  /-- E1: neues Vorbringen, das im ersten Rechtszug entgegen einer Frist nach § 83 Abs. 1a nicht vorgebracht wurde. -/
  newSubmissionMissedDeadline : Bool
  /-- E2: Zulassung würde die Erledigung des Beschlussverfahrens verzögern (freie Überzeugung des LAG). -/
  delaysProceedings : Bool
  /-- E3: der Beteiligte entschuldigt die Verzögerung nicht genügend. -/
  notExcused : Bool
  deriving DecidableEq, Repr

/-- Number of the three elements that hold (0 to 3). -/
def Section87Facts.satisfiedCount (f : Section87Facts) : Nat :=
  cond f.newSubmissionMissedDeadline 1 0 + cond f.delaysProceedings 1 0 + cond f.notExcused 1 0

/-- Three-valued verdict. Silent when the submission was not missed under the deadline;
    Holds only when all three elements hold; otherwise Negated. -/
def section87Verdict (f : Section87Facts) : StatutoryVerdict :=
  if f.newSubmissionMissedDeadline then
    (if f.delaysProceedings && f.notExcused
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No late new submission: § 87 Abs. 3 Satz 2 is not engaged. -/
def factsSilent : Section87Facts :=
  { newSubmissionMissedDeadline := false, delaysProceedings := false, notExcused := false }

/-- Late submission that would delay the proceedings and is not excused, but the delay is not
    established: the delay element fails (2 of 3). -/
def factsNoDelay : Section87Facts :=
  { newSubmissionMissedDeadline := true, delaysProceedings := false, notExcused := true }

/-- Late submission, delay established, not excused (3 of 3). -/
def factsRejectable : Section87Facts :=
  { newSubmissionMissedDeadline := true, delaysProceedings := true, notExcused := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section87Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the delay element fails. -/
theorem negated_witness : section87Verdict factsNoDelay = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three elements hold. -/
theorem holds_witness : section87Verdict factsRejectable = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied elements: establishing the delay
    flips Negated to Holds. -/
theorem boundary_witness :
    factsNoDelay.satisfiedCount = 2 ∧ factsRejectable.satisfiedCount = 3 ∧
    section87Verdict factsNoDelay = StatutoryVerdict.negated ∧
    section87Verdict factsRejectable = StatutoryVerdict.holds ∧
    factsRejectable.satisfiedCount = factsNoDelay.satisfiedCount + 1 := by
  decide

/-- Holds forces every element of § 87 Abs. 3 Satz 2. -/
theorem holds_requires_all_elements (f : Section87Facts)
    (h : section87Verdict f = StatutoryVerdict.holds) :
    f.newSubmissionMissedDeadline = true ∧ f.delaysProceedings = true ∧
    f.notExcused = true := by
  cases f with
  | mk n d e =>
    cases n <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when the late-submission element is absent. -/
theorem silent_requires_no_late_submission (f : Section87Facts)
    (h : section87Verdict f = StatutoryVerdict.silent) :
    f.newSubmissionMissedDeadline = false := by
  cases f with
  | mk n d e =>
    cases n <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.ArbggS87
