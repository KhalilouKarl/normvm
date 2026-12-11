import NormVM.DeonticCore

-- FamFG § 154 Satz 1 (Verweisung bei einseitiger Änderung des Aufenthalts des Kindes): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS154

open NormVM.DeonticCore

/-- Conditions of FamFG § 154 Satz 1 and the Satz 2 exceptions as Boolean facts about one proceeding. -/
structure Section154Facts where
  /-- Trigger: ein Elternteil hat den Aufenthalt des Kindes ohne vorherige Zustimmung des anderen Elternteils geändert. -/
  unilateralRelocation : Bool
  /-- Satz 2, Ausnahme: dem anderen Elternteil steht das Recht der Aufenthaltsbestimmung nicht zu. -/
  otherParentLacksResidenceRight : Bool
  /-- Satz 2, Ausnahme: die Änderung war zum Schutz des Kindes oder des betreuenden Elternteils erforderlich. -/
  relocationNecessaryForProtection : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no unilateral change of residence occurred;
    Holds only when the change occurred and neither Satz 2 exception applies;
    otherwise Negated. -/
def section154Verdict (f : Section154Facts) : StatutoryVerdict :=
  if f.unilateralRelocation then
    (if !f.otherParentLacksResidenceRight && !f.relocationNecessaryForProtection
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No unilateral change of residence: § 154 Satz 1 is not engaged. -/
def factsSilent : Section154Facts :=
  { unilateralRelocation := false, otherParentLacksResidenceRight := false,
    relocationNecessaryForProtection := false }

/-- Unilateral change of residence, no exception applies (all conditions met). -/
def factsHolds : Section154Facts :=
  { unilateralRelocation := true, otherParentLacksResidenceRight := false,
    relocationNecessaryForProtection := false }

/-- Same as factsHolds, but the other parent lacks the right of residence determination. -/
def factsOtherLacksRight : Section154Facts :=
  { unilateralRelocation := true, otherParentLacksResidenceRight := true,
    relocationNecessaryForProtection := false }

/-- Unilateral change of residence with both Satz 2 exceptions present. -/
def factsBothExceptions : Section154Facts :=
  { unilateralRelocation := true, otherParentLacksResidenceRight := true,
    relocationNecessaryForProtection := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section154Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section154Verdict factsBothExceptions = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section154Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the exception "other parent lacks the right of residence determination"
    from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section154Verdict factsHolds = StatutoryVerdict.holds ∧
    section154Verdict factsOtherLacksRight = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the absence of both Satz 2 exceptions. -/
theorem holds_requires_all_elements (f : Section154Facts)
    (h : section154Verdict f = StatutoryVerdict.holds) :
    f.unilateralRelocation = true ∧ f.otherParentLacksResidenceRight = false ∧
    f.relocationNecessaryForProtection = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no unilateral change of residence occurred. -/
theorem silent_requires_trigger (f : Section154Facts)
    (h : section154Verdict f = StatutoryVerdict.silent) :
    f.unilateralRelocation = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS154
