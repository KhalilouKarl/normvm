import NormVM.DeonticCore

-- ZPO § 64 (Hauptintervention): conditions of the intervention right as Boolean facts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS64

open NormVM.DeonticCore

/-- Conditions of ZPO § 64 (single sentence) as Boolean facts about one intervention. -/
structure Section64Facts where
  /-- Trigger: ein Rechtsstreit zwischen anderen Personen ist anhängig geworden. -/
  disputeBetweenOthersPending : Bool
  /-- Die Sache oder das Recht wird ganz oder teilweise für sich in Anspruch genommen. -/
  claimsSubjectInWholeOrPart : Bool
  /-- Die Geltendmachung erfolgt bis zur rechtskräftigen Entscheidung dieses Rechtsstreits. -/
  beforeFinalJudgment : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no dispute between others is pending;
    Holds only when the claim and the time condition both hold;
    otherwise Negated. -/
def section64Verdict (f : Section64Facts) : StatutoryVerdict :=
  if f.disputeBetweenOthersPending then
    (if f.claimsSubjectInWholeOrPart && f.beforeFinalJudgment
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No pending dispute between others: § 64 is not engaged. -/
def factsSilent : Section64Facts :=
  { disputeBetweenOthersPending := false, claimsSubjectInWholeOrPart := false,
    beforeFinalJudgment := false }

/-- Pending dispute, subject claimed in whole or in part, and the intervention is made
    before final judgment (all conditions met). -/
def factsHolds : Section64Facts :=
  { disputeBetweenOthersPending := true, claimsSubjectInWholeOrPart := true,
    beforeFinalJudgment := true }

/-- Same as factsHolds, but the intervention comes after final judgment. -/
def factsLate : Section64Facts :=
  { disputeBetweenOthersPending := true, claimsSubjectInWholeOrPart := true,
    beforeFinalJudgment := false }

/-- Pending dispute, but no claim to the subject at all. -/
def factsNoClaim : Section64Facts :=
  { disputeBetweenOthersPending := true, claimsSubjectInWholeOrPart := false,
    beforeFinalJudgment := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section64Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section64Verdict factsNoClaim = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section64Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the time condition from before to after final judgment
    turns Holds into Negated. -/
theorem boundary_witness :
    section64Verdict factsHolds = StatutoryVerdict.holds ∧
    section64Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the pending dispute, the claim and the time condition. -/
theorem holds_requires_all_elements (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.holds) :
    f.disputeBetweenOthersPending = true ∧ f.claimsSubjectInWholeOrPart = true ∧
    f.beforeFinalJudgment = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no dispute between others is pending. -/
theorem silent_requires_no_dispute (f : Section64Facts)
    (h : section64Verdict f = StatutoryVerdict.silent) :
    f.disputeBetweenOthersPending = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS64
