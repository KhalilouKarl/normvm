import NormVM.DeonticCore

-- ZPO § 566 Abs. 1 Satz 1 (Sprungrevision): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS566

open NormVM.DeonticCore

/-- Conditions of ZPO § 566 Abs. 1 Satz 1 as Boolean facts about one first-instance judgment. -/
structure Section566Facts where
  /-- Trigger: im ersten Rechtszug erlassenes Endurteil, das ohne Zulassung der Berufung unterliegt. -/
  firstInstanceJudgmentWithoutLeave : Bool
  /-- Auf Antrag (Sprungrevision wird auf Antrag eingelegt). -/
  applicationFiled : Bool
  /-- Nr. 1: der Gegner willigt in die Übergehung der Berufungsinstanz ein. -/
  opponentConsents : Bool
  /-- Nr. 2: das Revisionsgericht lässt die Sprungrevision zu. -/
  revisionCourtAdmits : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the judgment is not a first-instance Endurteil appealable
    without leave; Holds only when every condition of Abs. 1 Satz 1 holds; otherwise Negated. -/
def section566Verdict (f : Section566Facts) : StatutoryVerdict :=
  if f.firstInstanceJudgmentWithoutLeave then
    (if f.applicationFiled && f.opponentConsents && f.revisionCourtAdmits
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No first-instance judgment appealable without leave: § 566 Abs. 1 is not engaged. -/
def factsSilent : Section566Facts :=
  { firstInstanceJudgmentWithoutLeave := false, applicationFiled := false,
    opponentConsents := false, revisionCourtAdmits := false }

/-- Judgment appealable without leave, direct revision applied for, opponent consents,
    revision court admits (all conditions met). -/
def factsHolds : Section566Facts :=
  { firstInstanceJudgmentWithoutLeave := true, applicationFiled := true,
    opponentConsents := true, revisionCourtAdmits := true }

/-- Same as factsHolds, but the opponent does not consent (Nr. 1 fails). -/
def factsNoConsent : Section566Facts :=
  { firstInstanceJudgmentWithoutLeave := true, applicationFiled := true,
    opponentConsents := false, revisionCourtAdmits := true }

/-- Judgment appealable without leave, but neither application nor consent nor admission. -/
def factsMultiFail : Section566Facts :=
  { firstInstanceJudgmentWithoutLeave := true, applicationFiled := false,
    opponentConsents := false, revisionCourtAdmits := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section566Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section566Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section566Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the consent of the opponent (Nr. 1) from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section566Verdict factsHolds = StatutoryVerdict.holds ∧
    section566Verdict factsNoConsent = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section566Facts)
    (h : section566Verdict f = StatutoryVerdict.holds) :
    f.firstInstanceJudgmentWithoutLeave = true ∧ f.applicationFiled = true ∧
    f.opponentConsents = true ∧ f.revisionCourtAdmits = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_judgment (f : Section566Facts)
    (h : section566Verdict f = StatutoryVerdict.silent) :
    f.firstInstanceJudgmentWithoutLeave = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.ZpoS566
