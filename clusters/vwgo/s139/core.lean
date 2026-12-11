import NormVM.DeonticCore

-- VwGO § 139 Abs. 1 (Einlegung der Revision): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS139

open NormVM.DeonticCore

/-- Conditions of VwGO § 139 Abs. 1 as Boolean facts about one revision. -/
structure Section139Facts where
  /-- Trigger: das Urteil wird mit der Revision angefochten. -/
  revisionAgainstJudgment : Bool
  /-- Satz 1: innerhalb eines Monats nach Zustellung eingelegt. -/
  filedWithinOneMonth : Bool
  /-- Satz 1: schriftlich eingelegt. -/
  filedInWriting : Bool
  /-- Satz 1 und 2: bei dem Gericht, dessen Urteil angefochten wird, oder beim Bundesverwaltungsgericht eingelegt. -/
  filedWithCompetentCourt : Bool
  /-- Satz 3: die Revision bezeichnet das angefochtene Urteil. -/
  judgmentDesignated : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no judgment is challenged by revision;
    Holds only when every condition holds; otherwise Negated. -/
def section139Verdict (f : Section139Facts) : StatutoryVerdict :=
  if f.revisionAgainstJudgment then
    (if f.filedWithinOneMonth && f.filedInWriting && f.filedWithCompetentCourt
        && f.judgmentDesignated
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No revision against the judgment: § 139 Abs. 1 is not engaged. -/
def factsSilent : Section139Facts :=
  { revisionAgainstJudgment := false, filedWithinOneMonth := false, filedInWriting := false,
    filedWithCompetentCourt := false, judgmentDesignated := false }

/-- Revision filed within one month, in writing, with a competent court, designating the judgment. -/
def factsHolds : Section139Facts :=
  { revisionAgainstJudgment := true, filedWithinOneMonth := true, filedInWriting := true,
    filedWithCompetentCourt := true, judgmentDesignated := true }

/-- Same as factsHolds, but the revision was filed outside the one-month period. -/
def factsLate : Section139Facts :=
  { revisionAgainstJudgment := true, filedWithinOneMonth := false, filedInWriting := true,
    filedWithCompetentCourt := true, judgmentDesignated := true }

/-- Several conditions failing: not in writing, no competent court, judgment not designated. -/
def factsMultiFail : Section139Facts :=
  { revisionAgainstJudgment := true, filedWithinOneMonth := true, filedInWriting := false,
    filedWithCompetentCourt := false, judgmentDesignated := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section139Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section139Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section139Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the one-month condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section139Verdict factsHolds = StatutoryVerdict.holds ∧
    section139Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 and the trigger. -/
theorem holds_requires_all_elements (f : Section139Facts)
    (h : section139Verdict f = StatutoryVerdict.holds) :
    f.revisionAgainstJudgment = true ∧ f.filedWithinOneMonth = true ∧
    f.filedInWriting = true ∧ f.filedWithCompetentCourt = true ∧
    f.judgmentDesignated = true := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

/-- Silent is reached only when no judgment is challenged by revision. -/
theorem silent_requires_no_revision (f : Section139Facts)
    (h : section139Verdict f = StatutoryVerdict.silent) :
    f.revisionAgainstJudgment = false := by
  cases f with
  | mk a b c d e =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> revert h <;> decide

end NormVM.Clusters.VwgoS139
