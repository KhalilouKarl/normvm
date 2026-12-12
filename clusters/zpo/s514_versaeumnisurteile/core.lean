import NormVM.DeonticCore

-- ZPO § 514 Abs. 2 (Berufung gegen ein Versäumnisurteil): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS514

open NormVM.DeonticCore

/-- Conditions of ZPO § 514 Abs. 2 as Boolean facts about one appeal against a default judgment. -/
structure Section514Facts where
  /-- Trigger: gegen das Versäumnisurteil wird Berufung oder Anschlussberufung eingelegt. -/
  appealAgainstVu : Bool
  /-- Satz 1: gegen das Versäumnisurteil ist der Einspruch an sich nicht statthaft. -/
  einspruchNotStatthaft : Bool
  /-- Satz 1: die Berufung wird darauf gestützt, dass der Fall der schuldhaften Versäumung nicht vorgelegen habe. -/
  appealGroundsNoCulpableDefault : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appeal against a default judgment is brought;
    Holds only when both conditions of Abs. 2 hold; otherwise Negated. -/
def section514Verdict (f : Section514Facts) : StatutoryVerdict :=
  if f.appealAgainstVu then
    (if f.einspruchNotStatthaft && f.appealGroundsNoCulpableDefault
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No appeal against a default judgment: § 514 Abs. 2 is not engaged. -/
def factsSilent : Section514Facts :=
  { appealAgainstVu := false, einspruchNotStatthaft := false,
    appealGroundsNoCulpableDefault := false }

/-- Appeal against a default judgment where the objection is not admissible and the appeal
    rests on the ground that no culpable default existed (all conditions met). -/
def factsHolds : Section514Facts :=
  { appealAgainstVu := true, einspruchNotStatthaft := true,
    appealGroundsNoCulpableDefault := true }

/-- Same as factsHolds, but the appeal does not rest on the ground of absent culpable default. -/
def factsGroundMissing : Section514Facts :=
  { appealAgainstVu := true, einspruchNotStatthaft := true,
    appealGroundsNoCulpableDefault := false }

/-- Appeal against a default judgment where neither condition of Abs. 2 holds. -/
def factsMultiFail : Section514Facts :=
  { appealAgainstVu := true, einspruchNotStatthaft := false,
    appealGroundsNoCulpableDefault := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section514Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section514Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section514Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the ground of absent culpable default from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section514Verdict factsHolds = StatutoryVerdict.holds ∧
    section514Verdict factsGroundMissing = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 and the trigger. -/
theorem holds_requires_all_elements (f : Section514Facts)
    (h : section514Verdict f = StatutoryVerdict.holds) :
    f.appealAgainstVu = true ∧ f.einspruchNotStatthaft = true ∧
    f.appealGroundsNoCulpableDefault = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no appeal against a default judgment is brought. -/
theorem silent_requires_no_appeal (f : Section514Facts)
    (h : section514Verdict f = StatutoryVerdict.silent) :
    f.appealAgainstVu = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS514
