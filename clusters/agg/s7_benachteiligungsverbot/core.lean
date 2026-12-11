import NormVM.DeonticCore

-- AGG § 7 Abs. 1 (Benachteiligungsverbot): formal condition test for one subsection.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AggS7

open NormVM.DeonticCore

/-- The three conditions of AGG § 7 Abs. 1 as Boolean facts about one case. -/
structure Section7Facts where
  /-- E1: Beschäftigte wird benachteiligt. -/
  employeeDisadvantaged : Bool
  /-- E2: Benachteiligung wegen eines in § 1 genannten Grundes. -/
  groundActual : Bool
  /-- E3: benachteiligende Person nimmt das Vorliegen des Grundes nur an. -/
  groundAssumed : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 7 Abs. 1 verdict. Silent when no disadvantage is present;
    Holds when the disadvantage is present and the ground is actual or only assumed;
    otherwise Negated. -/
def section7Verdict (f : Section7Facts) : StatutoryVerdict :=
  if f.employeeDisadvantaged then
    (if f.groundActual || f.groundAssumed then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No disadvantage at all: § 7 Abs. 1 is not engaged. -/
def factsSilent : Section7Facts :=
  { employeeDisadvantaged := false, groundActual := false, groundAssumed := false }

/-- Disadvantage without any ground: the prohibition is not met. -/
def factsNoGround : Section7Facts :=
  { employeeDisadvantaged := true, groundActual := false, groundAssumed := false }

/-- Disadvantage because of an actual ground named in § 1. -/
def factsActualGround : Section7Facts :=
  { employeeDisadvantaged := true, groundActual := true, groundAssumed := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section7Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a disadvantage without any ground. -/
theorem negated_witness : section7Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a disadvantage because of an actual ground. -/
theorem holds_witness : section7Verdict factsActualGround = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two facts differ only in E2 (groundActual),
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    section7Verdict factsNoGround = StatutoryVerdict.negated ∧
    section7Verdict factsActualGround = StatutoryVerdict.holds ∧
    factsNoGround.employeeDisadvantaged = factsActualGround.employeeDisadvantaged ∧
    factsNoGround.groundAssumed = factsActualGround.groundAssumed ∧
    factsNoGround.groundActual = false ∧ factsActualGround.groundActual = true := by
  decide

/-- Holds forces the disadvantage and at least one of the two ground conditions. -/
theorem holds_requires_disadvantage_and_ground (f : Section7Facts)
    (h : section7Verdict f = StatutoryVerdict.holds) :
    f.employeeDisadvantaged = true ∧ (f.groundActual = true ∨ f.groundAssumed = true) := by
  cases f with
  | mk d a s =>
    cases d <;> cases a <;> cases s <;> revert h <;> decide

/-- Silent is reached only when no disadvantage is present. -/
theorem silent_requires_no_disadvantage (f : Section7Facts)
    (h : section7Verdict f = StatutoryVerdict.silent) :
    f.employeeDisadvantaged = false := by
  cases f with
  | mk d a s =>
    cases d <;> cases a <;> cases s <;> revert h <;> decide

end NormVM.Clusters.AggS7
