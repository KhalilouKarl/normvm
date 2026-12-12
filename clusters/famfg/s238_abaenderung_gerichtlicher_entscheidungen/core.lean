import NormVM.DeonticCore

-- FamFG § 238 Abs. 1 (Abänderung einer in der Hauptsache ergangenen Endentscheidung
-- über wiederkehrende Leistungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS238

open NormVM.DeonticCore

/-- Conditions of FamFG § 238 Abs. 1 as Boolean facts about one request for modification. -/
structure Section238Facts where
  /-- Trigger: die Entscheidung ist eine in der Hauptsache ergangene Endentscheidung. -/
  finalDecisionInMainProceedings : Bool
  /-- Satz 1: die Endentscheidung enthält eine Verpflichtung zu künftig fällig werdenden
      wiederkehrenden Leistungen. -/
  recurringFutureObligation : Bool
  /-- Satz 2: der Antragsteller trägt Tatsachen vor, aus denen sich eine wesentliche
      Veränderung der tatsächlichen oder rechtlichen Verhältnisse ergibt. -/
  substantialChangeAlleged : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the decision is not a final decision in the main
    proceedings; Holds only when the decision contains a recurring future obligation and
    the applicant submits facts showing a substantial change; otherwise Negated. -/
def section238Verdict (f : Section238Facts) : StatutoryVerdict :=
  if f.finalDecisionInMainProceedings then
    (if f.recurringFutureObligation && f.substantialChangeAlleged
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a final decision in the main proceedings: § 238 Abs. 1 is not engaged. -/
def factsSilent : Section238Facts :=
  { finalDecisionInMainProceedings := false, recurringFutureObligation := false,
    substantialChangeAlleged := false }

/-- Final decision with a recurring future obligation and facts showing a substantial change. -/
def factsHolds : Section238Facts :=
  { finalDecisionInMainProceedings := true, recurringFutureObligation := true,
    substantialChangeAlleged := true }

/-- Same as factsHolds, but no recurring future obligation is contained in the decision. -/
def factsNoRecurring : Section238Facts :=
  { finalDecisionInMainProceedings := true, recurringFutureObligation := false,
    substantialChangeAlleged := true }

/-- Final decision with several conditions failing. -/
def factsMultiFail : Section238Facts :=
  { finalDecisionInMainProceedings := true, recurringFutureObligation := false,
    substantialChangeAlleged := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section238Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section238Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section238Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the recurring future obligation from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section238Verdict factsHolds = StatutoryVerdict.holds ∧
    section238Verdict factsNoRecurring = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 (trigger, Satz 1 and Satz 2). -/
theorem holds_requires_all_elements (f : Section238Facts)
    (h : section238Verdict f = StatutoryVerdict.holds) :
    f.finalDecisionInMainProceedings = true ∧ f.recurringFutureObligation = true ∧
    f.substantialChangeAlleged = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the decision is not a final decision in the main proceedings. -/
theorem silent_requires_no_trigger (f : Section238Facts)
    (h : section238Verdict f = StatutoryVerdict.silent) :
    f.finalDecisionInMainProceedings = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS238
