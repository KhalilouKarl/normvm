import NormVM.DeonticCore

-- ZPO § 767 Abs. 2 Satz 1 (Zulässigkeit von Einwendungen gegen den titulierten Anspruch): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS767

open NormVM.DeonticCore

/-- Conditions of ZPO § 767 Abs. 2 Satz 1 as Boolean facts about one objection. -/
structure Section767Facts where
  /-- Trigger: die Einwendung betrifft den durch das Urteil festgestellten Anspruch selbst (Abs. 1). -/
  objectionAgainstClaim : Bool
  /-- Abs. 2: die Gründe sind nach dem Schluss der mündlichen Verhandlung entstanden. -/
  groundsAroseAfterOralHearing : Bool
  /-- Abs. 2: die Gründe können nicht mehr durch Einspruch geltend gemacht werden. -/
  notRaisableByEinspruch : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the objection is not one against the claim itself;
    Holds only when both conditions of Abs. 2 Satz 1 hold; otherwise Negated. -/
def section767Verdict (f : Section767Facts) : StatutoryVerdict :=
  if f.objectionAgainstClaim then
    (if f.groundsAroseAfterOralHearing && f.notRaisableByEinspruch
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No objection against the claim itself: § 767 Abs. 2 is not engaged. -/
def factsSilent : Section767Facts :=
  { objectionAgainstClaim := false, groundsAroseAfterOralHearing := false,
    notRaisableByEinspruch := false }

/-- Objection against the claim; grounds arose after the oral hearing and can no longer be
    raised by Einspruch (both conditions met). -/
def factsHolds : Section767Facts :=
  { objectionAgainstClaim := true, groundsAroseAfterOralHearing := true,
    notRaisableByEinspruch := true }

/-- Same as factsHolds, but the grounds arose before the close of the oral hearing. -/
def factsGroundsEarly : Section767Facts :=
  { objectionAgainstClaim := true, groundsAroseAfterOralHearing := false,
    notRaisableByEinspruch := true }

/-- Objection against the claim where both conditions fail. -/
def factsMultiFail : Section767Facts :=
  { objectionAgainstClaim := true, groundsAroseAfterOralHearing := false,
    notRaisableByEinspruch := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section767Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section767Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section767Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the timing condition (grounds arose after the oral hearing)
    turns Holds into Negated. -/
theorem boundary_witness :
    section767Verdict factsHolds = StatutoryVerdict.holds ∧
    section767Verdict factsGroundsEarly = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section767Facts)
    (h : section767Verdict f = StatutoryVerdict.holds) :
    f.objectionAgainstClaim = true ∧ f.groundsAroseAfterOralHearing = true ∧
    f.notRaisableByEinspruch = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the objection is not one against the claim itself. -/
theorem silent_requires_no_objection (f : Section767Facts)
    (h : section767Verdict f = StatutoryVerdict.silent) :
    f.objectionAgainstClaim = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS767
