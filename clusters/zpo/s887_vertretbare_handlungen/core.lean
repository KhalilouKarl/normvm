import NormVM.DeonticCore

-- ZPO § 887 Abs. 1 (Vornahme einer vertretbaren Handlung durch den Gläubiger).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS887

open NormVM.DeonticCore

/-- Conditions of ZPO § 887 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Section887Facts where
  /-- Trigger: der Schuldner erfüllt die Verpflichtung, eine Handlung vorzunehmen, nicht. -/
  obligationToActNotFulfilled : Bool
  /-- Satz 1: die Handlung kann durch einen Dritten vorgenommen werden. -/
  actPerformableByThird : Bool
  /-- Satz 1: der Gläubiger beantragt die Ermächtigung. -/
  authorizationAppliedFor : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the debtor does fulfil the obligation (norm not engaged);
    Holds only when every condition of Abs. 1 Satz 1 holds; otherwise Negated. -/
def section887Verdict (f : Section887Facts) : StatutoryVerdict :=
  if f.obligationToActNotFulfilled then
    (if f.actPerformableByThird && f.authorizationAppliedFor
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Obligation fulfilled: § 887 Abs. 1 is not engaged. -/
def factsSilent : Section887Facts :=
  { obligationToActNotFulfilled := false, actPerformableByThird := false,
    authorizationAppliedFor := false }

/-- Obligation not fulfilled, act performable by a third party, authorization applied for. -/
def factsHolds : Section887Facts :=
  { obligationToActNotFulfilled := true, actPerformableByThird := true,
    authorizationAppliedFor := true }

/-- Same as factsHolds, but no application for authorization has been made. -/
def factsNoApplication : Section887Facts :=
  { obligationToActNotFulfilled := true, actPerformableByThird := true,
    authorizationAppliedFor := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section887Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the act is not performable by a third party and no application
    has been made. -/
theorem negated_witness :
    section887Verdict
      { obligationToActNotFulfilled := true, actPerformableByThird := false,
        authorizationAppliedFor := false } = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section887Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application for authorization from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section887Verdict factsHolds = StatutoryVerdict.holds ∧
    section887Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1 and the engaged trigger. -/
theorem holds_requires_all_elements (f : Section887Facts)
    (h : section887Verdict f = StatutoryVerdict.holds) :
    f.obligationToActNotFulfilled = true ∧ f.actPerformableByThird = true ∧
    f.authorizationAppliedFor = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the debtor does not fail to fulfil the obligation. -/
theorem silent_requires_no_trigger (f : Section887Facts)
    (h : section887Verdict f = StatutoryVerdict.silent) :
    f.obligationToActNotFulfilled = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS887
