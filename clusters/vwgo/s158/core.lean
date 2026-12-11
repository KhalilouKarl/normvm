import NormVM.DeonticCore

-- VwGO § 158 Abs. 1 and 2 (Anfechtbarkeit der Kostenentscheidung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS158

open NormVM.DeonticCore

/-- Conditions of VwGO § 158 Abs. 1 and Abs. 2 as Boolean facts about one challenge of a cost decision. -/
structure Section158Facts where
  /-- Trigger: die Anfechtung der Entscheidung über die Kosten. -/
  costChallenged : Bool
  /-- Abs. 2: eine Entscheidung in der Hauptsache ist ergangen. -/
  mainDecisionIssued : Bool
  /-- Abs. 1: gegen die Entscheidung in der Hauptsache ist ein Rechtsmittel eingelegt. -/
  mainAppealFiled : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no cost decision is challenged;
    Holds when no main decision has been issued, or no appeal has been filed against it;
    otherwise Negated. -/
def section158Verdict (f : Section158Facts) : StatutoryVerdict :=
  if f.costChallenged then
    (if !(f.mainDecisionIssued && f.mainAppealFiled)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No challenge of the cost decision: § 158 is not engaged. -/
def factsSilent : Section158Facts :=
  { costChallenged := false, mainDecisionIssued := false, mainAppealFiled := false }

/-- Challenge with a main decision and no appeal filed against it. -/
def factsHolds : Section158Facts :=
  { costChallenged := true, mainDecisionIssued := true, mainAppealFiled := false }

/-- Challenge with a main decision and an appeal filed against it. -/
def factsNegated : Section158Facts :=
  { costChallenged := true, mainDecisionIssued := true, mainAppealFiled := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section158Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section158Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section158Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the appeal from not filed to filed turns Holds into Negated. -/
theorem boundary_witness :
    section158Verdict factsHolds = StatutoryVerdict.holds ∧
    section158Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger. -/
theorem holds_requires_trigger (f : Section158Facts)
    (h : section158Verdict f = StatutoryVerdict.holds) :
    f.costChallenged = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Holds forces that not both a main decision was issued and an appeal was filed against it. -/
theorem holds_requires_not_both (f : Section158Facts)
    (h : section158Verdict f = StatutoryVerdict.holds) :
    (f.mainDecisionIssued && f.mainAppealFiled) = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no cost decision is challenged. -/
theorem silent_requires_no_challenge (f : Section158Facts)
    (h : section158Verdict f = StatutoryVerdict.silent) :
    f.costChallenged = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS158
