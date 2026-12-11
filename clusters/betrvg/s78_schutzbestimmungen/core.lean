import NormVM.DeonticCore

-- BetrVG § 78 Satz 1 (Störungs- und Behinderungsverbot): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS78

open NormVM.DeonticCore

/-- The three conditions of BetrVG § 78 Satz 1 as Boolean facts about one case. -/
structure Section78Facts where
  /-- E1: Mitglied einer in Satz 1 genannten Vertretung oder Stelle. -/
  protectedBodyMember : Bool
  /-- E2: betroffen in der Ausübung der Tätigkeit. -/
  inExerciseOfActivity : Bool
  /-- E3: gestört oder behindert (either alternative). -/
  disturbedOrHindered : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 fails; Holds only when E1 to E3 all hold; otherwise Negated. -/
def section78Verdict (f : Section78Facts) : StatutoryVerdict :=
  if f.protectedBodyMember then
    (if f.inExerciseOfActivity && f.disturbedOrHindered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No membership in a body named in Satz 1: the rule is not engaged. -/
def factsSilent : Section78Facts :=
  { protectedBodyMember := false, inExerciseOfActivity := false, disturbedOrHindered := false }

/-- Member, but not disturbed in the exercise of the activity (E2 and E3 cannot both be met). -/
def factsNotDisturbed : Section78Facts :=
  { protectedBodyMember := true, inExerciseOfActivity := true, disturbedOrHindered := false }

/-- Member, disturbed or hindered in the exercise of the activity: all three conditions hold. -/
def factsHolds : Section78Facts :=
  { protectedBodyMember := true, inExerciseOfActivity := true, disturbedOrHindered := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section78Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a member who is not disturbed. -/
theorem negated_witness : section78Verdict factsNotDisturbed = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a member disturbed in the exercise of the activity. -/
theorem holds_witness : section78Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: two inputs that differ only in E3 (disturbed or hindered) receive different verdicts. -/
theorem boundary_witness :
    factsHolds.disturbedOrHindered = true ∧ factsNotDisturbed.disturbedOrHindered = false ∧
    factsHolds.inExerciseOfActivity = factsNotDisturbed.inExerciseOfActivity ∧
    factsHolds.protectedBodyMember = factsNotDisturbed.protectedBodyMember ∧
    section78Verdict factsHolds = StatutoryVerdict.holds ∧
    section78Verdict factsNotDisturbed = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition, including E1 (membership) and E3 (disturbance or hindrance). -/
theorem holds_requires_all_elements (f : Section78Facts)
    (h : section78Verdict f = StatutoryVerdict.holds) :
    f.protectedBodyMember = true ∧ f.inExerciseOfActivity = true ∧
    f.disturbedOrHindered = true := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

/-- Silent is reached only when E1 (membership in a named body) is absent. -/
theorem silent_requires_no_member (f : Section78Facts)
    (h : section78Verdict f = StatutoryVerdict.silent) :
    f.protectedBodyMember = false := by
  cases f with
  | mk e1 e2 e3 =>
    cases e1 <;> cases e2 <;> cases e3 <;> revert h <;> decide

end NormVM.Clusters.BetrvgS78
