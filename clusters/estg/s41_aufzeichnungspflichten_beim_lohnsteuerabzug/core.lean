import NormVM.DeonticCore

-- EStG § 41 Abs. 1 Satz 5 (Vermerk U im Lohnkonto): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS41

open NormVM.DeonticCore

/-- Conditions of EStG § 41 Abs. 1 Satz 5 as facts about one employment case. -/
structure Section41Facts where
  /-- Trigger: der Fall tritt während der Dauer des Dienstverhältnisses ein. -/
  duringEmployment : Bool
  /-- Ausschluss: der Fall ist einer der in Satz 4 genannten Fälle. -/
  inSatz4Case : Bool
  /-- Aufeinander folgende Arbeitstage, an denen der Anspruch auf Arbeitslohn im Wesentlichen
      weggefallen ist. -/
  lapsedWorkingDays : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the case does not arise during the employment;
    Holds only when the case is not one of the Satz 4 cases and at least five consecutive
    working days are reached; otherwise Negated. -/
def section41Verdict (f : Section41Facts) : StatutoryVerdict :=
  if f.duringEmployment then
    (if !f.inSatz4Case && decide (5 ≤ f.lapsedWorkingDays)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Outside the employment relationship: § 41 Abs. 1 Satz 5 is not engaged. -/
def factsSilent : Section41Facts :=
  { duringEmployment := false, inSatz4Case := false, lapsedWorkingDays := 0 }

/-- During employment, not a Satz 4 case, five consecutive working days (all conditions met). -/
def factsHolds : Section41Facts :=
  { duringEmployment := true, inSatz4Case := false, lapsedWorkingDays := 5 }

/-- Same as factsHolds, but the case is one of the Satz 4 cases. -/
def factsSatz4 : Section41Facts :=
  { duringEmployment := true, inSatz4Case := true, lapsedWorkingDays := 5 }

/-- During employment, not a Satz 4 case, but only four consecutive working days. -/
def factsShort : Section41Facts :=
  { duringEmployment := true, inSatz4Case := false, lapsedWorkingDays := 4 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section41Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section41Verdict factsShort = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section41Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the integer threshold, four versus five consecutive working days, with all other
    facts fixed, turns Negated into Holds. -/
theorem boundary_witness :
    section41Verdict factsShort = StatutoryVerdict.negated ∧
    section41Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger, the absence of the Satz 4 exclusion, and the five-day threshold. -/
theorem holds_requires_all_elements (f : Section41Facts)
    (h : section41Verdict f = StatutoryVerdict.holds) :
    f.duringEmployment = true ∧ f.inSatz4Case = false ∧ 5 ≤ f.lapsedWorkingDays := by
  cases f with
  | mk a b c =>
    by_cases hc : 5 ≤ c
    · cases a <;> cases b <;>
        first
        | exact ⟨rfl, rfl, hc⟩
        | cases h
    · cases a <;> cases b <;>
        first
        | cases h
        | (unfold section41Verdict at h; dsimp only at h; rw [decide_eq_false hc] at h; cases h)

/-- Silent is reached only when the case does not arise during the employment. -/
theorem silent_requires_no_employment (f : Section41Facts)
    (h : section41Verdict f = StatutoryVerdict.silent) :
    f.duringEmployment = false := by
  cases f with
  | mk a b c =>
    by_cases hc : 5 ≤ c
    · cases a <;> cases b <;>
        first
        | rfl
        | cases h
        | (unfold section41Verdict at h; dsimp only at h; rw [decide_eq_true hc] at h; cases h)
    · cases a <;> cases b <;>
        first
        | rfl
        | cases h
        | (unfold section41Verdict at h; dsimp only at h; rw [decide_eq_false hc] at h; cases h)

end NormVM.Clusters.EstgS41
