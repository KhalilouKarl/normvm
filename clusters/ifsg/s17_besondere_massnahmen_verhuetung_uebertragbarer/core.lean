import NormVM.DeonticCore

-- IfSG § 17 Abs. 3 Satz 2 (Beauftragung geeigneter Fachkräfte durch die zuständige Behörde):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.IfsgS17

open NormVM.DeonticCore

/-- Conditions of IfSG § 17 Abs. 3 Satz 2 as Boolean facts about one measure. -/
structure Section17Facts where
  /-- Trigger: die Durchführung der Maßnahme erfordert besondere Sachkunde (Abs. 3 Satz 1). -/
  specialExpertiseRequired : Bool
  /-- Satz 2: die Beauftragung ist zur wirksamen Bekämpfung notwendig. -/
  necessaryForEffectiveCombat : Bool
  /-- Satz 2: der Verpflichtete kann die Maßnahme nicht durchführen, kommt einer Anordnung
      nach Satz 1 nicht nach oder wird voraussichtlich nicht rechtzeitig nachkommen. -/
  obligeeCannotOrWillNotComply : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the measure requires no special expertise;
    Holds only when every condition of Satz 2 holds; otherwise Negated. -/
def section17Verdict (f : Section17Facts) : StatutoryVerdict :=
  if f.specialExpertiseRequired then
    (if f.necessaryForEffectiveCombat && f.obligeeCannotOrWillNotComply
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No special expertise required: Satz 2 is not engaged. -/
def factsSilent : Section17Facts :=
  { specialExpertiseRequired := false, necessaryForEffectiveCombat := false,
    obligeeCannotOrWillNotComply := false }

/-- Special expertise required, commissioning necessary, and the obligated person cannot
    or will not comply in time. -/
def factsHolds : Section17Facts :=
  { specialExpertiseRequired := true, necessaryForEffectiveCombat := true,
    obligeeCannotOrWillNotComply := true }

/-- Same as factsHolds, but the obligated person can and will carry out the measure. -/
def factsObligeeComplies : Section17Facts :=
  { specialExpertiseRequired := true, necessaryForEffectiveCombat := true,
    obligeeCannotOrWillNotComply := false }

/-- Special expertise required, but neither commissioning necessary nor obligated person failing. -/
def factsMultiFail : Section17Facts :=
  { specialExpertiseRequired := true, necessaryForEffectiveCombat := false,
    obligeeCannotOrWillNotComply := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section17Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section17Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section17Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the obligated-person element from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section17Verdict factsHolds = StatutoryVerdict.holds ∧
    section17Verdict factsObligeeComplies = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 2 and the trigger. -/
theorem holds_requires_all_elements (f : Section17Facts)
    (h : section17Verdict f = StatutoryVerdict.holds) :
    f.specialExpertiseRequired = true ∧ f.necessaryForEffectiveCombat = true ∧
    f.obligeeCannotOrWillNotComply = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.IfsgS17
