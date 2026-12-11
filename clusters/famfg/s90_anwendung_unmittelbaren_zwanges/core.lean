import NormVM.DeonticCore

-- FamFG § 90 Abs. 2 (unmittelbarer Zwang gegen ein Kind): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS90

open NormVM.DeonticCore

/-- Conditions of FamFG § 90 Abs. 2 as Boolean facts about one coercive measure. -/
structure Section90Facts where
  /-- Trigger: unmittelbarer Zwang ist gegen ein Kind anzuwenden. -/
  childCoercion : Bool
  /-- Satz 1: das Kind soll herausgegeben werden, um das Umgangsrecht auszuüben. -/
  umgangsrechtHerausgabe : Bool
  /-- Satz 2: unter Berücksichtigung des Kindeswohls gerechtfertigt. -/
  kindeswohlGerechtfertigt : Bool
  /-- Satz 2: Durchsetzung mit milderen Mitteln nicht möglich. -/
  milderMittelUnmoeglich : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no coercion is applied against a child;
    Holds only when the Umgangsrecht exclusion of Satz 1 is absent and both Satz 2 conditions hold;
    otherwise Negated. -/
def section90Verdict (f : Section90Facts) : StatutoryVerdict :=
  if f.childCoercion then
    (if !f.umgangsrechtHerausgabe && f.kindeswohlGerechtfertigt && f.milderMittelUnmoeglich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No coercion against a child: § 90 Abs. 2 is not engaged. -/
def factsSilent : Section90Facts :=
  { childCoercion := false, umgangsrechtHerausgabe := false, kindeswohlGerechtfertigt := false,
    milderMittelUnmoeglich := false }

/-- Coercion against a child, no Umgangsrecht exclusion, Kindeswohl justified,
    milder means not possible (all conditions met). -/
def factsHolds : Section90Facts :=
  { childCoercion := true, umgangsrechtHerausgabe := false, kindeswohlGerechtfertigt := true,
    milderMittelUnmoeglich := true }

/-- Same as factsHolds, but the child is to be handed over to exercise a right of access. -/
def factsUmgangsrecht : Section90Facts :=
  { childCoercion := true, umgangsrechtHerausgabe := true, kindeswohlGerechtfertigt := true,
    milderMittelUnmoeglich := true }

/-- Coercion against a child with both Satz 2 conditions failing. -/
def factsMultiFail : Section90Facts :=
  { childCoercion := true, umgangsrechtHerausgabe := false, kindeswohlGerechtfertigt := false,
    milderMittelUnmoeglich := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section90Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section90Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section90Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Umgangsrecht exclusion of Satz 1 from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section90Verdict factsHolds = StatutoryVerdict.holds ∧
    section90Verdict factsUmgangsrecht = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the absence of the Satz 1 exclusion and both Satz 2 conditions. -/
theorem holds_requires_all_elements (f : Section90Facts)
    (h : section90Verdict f = StatutoryVerdict.holds) :
    f.childCoercion = true ∧ f.umgangsrechtHerausgabe = false ∧
    f.kindeswohlGerechtfertigt = true ∧ f.milderMittelUnmoeglich = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no coercion is applied against a child. -/
theorem silent_requires_no_child (f : Section90Facts)
    (h : section90Verdict f = StatutoryVerdict.silent) :
    f.childCoercion = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS90
