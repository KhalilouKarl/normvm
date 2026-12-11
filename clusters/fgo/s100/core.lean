import NormVM.DeonticCore

-- FGO § 100 Abs. 1 Satz 1: Aufhebung eines angefochtenen Verwaltungsakts.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS100

open NormVM.DeonticCore

/-- The three conditions of FGO § 100 Abs. 1 Satz 1 as Boolean facts about one case. -/
structure Section100Facts where
  /-- Ein angefochtener Verwaltungsakt liegt vor (Auslöser). -/
  challengedActExists : Bool
  /-- Der angefochtene Verwaltungsakt ist rechtswidrig. -/
  actUnlawful : Bool
  /-- Der Kläger ist dadurch in seinen Rechten verletzt. -/
  plaintiffRightsViolated : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no challenged act exists;
    Holds only when all three conditions hold; otherwise Negated. -/
def section100Verdict (f : Section100Facts) : StatutoryVerdict :=
  if f.challengedActExists then
    (if f.actUnlawful && f.plaintiffRightsViolated
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No challenged act: § 100 is not engaged. -/
def factsSilent : Section100Facts :=
  { challengedActExists := false, actUnlawful := false, plaintiffRightsViolated := false }

/-- Challenged act that is lawful: the annulment condition fails. -/
def factsLawfulAct : Section100Facts :=
  { challengedActExists := true, actUnlawful := false, plaintiffRightsViolated := false }

/-- Unlawful act, but the plaintiff's rights are not violated. -/
def factsRightsNotViolated : Section100Facts :=
  { challengedActExists := true, actUnlawful := true, plaintiffRightsViolated := false }

/-- Unlawful act that violates the plaintiff's rights (3 of 3). -/
def factsAct : Section100Facts :=
  { challengedActExists := true, actUnlawful := true, plaintiffRightsViolated := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section100Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a lawful challenged act is not annulled. -/
theorem negated_witness : section100Verdict factsLawfulAct = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an unlawful act violating the plaintiff's rights. -/
theorem holds_witness : section100Verdict factsAct = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two cases differ only in plaintiffRightsViolated,
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    section100Verdict factsRightsNotViolated = StatutoryVerdict.negated ∧
    section100Verdict factsAct = StatutoryVerdict.holds ∧
    factsRightsNotViolated.challengedActExists = factsAct.challengedActExists ∧
    factsRightsNotViolated.actUnlawful = factsAct.actUnlawful ∧
    factsRightsNotViolated.plaintiffRightsViolated = false ∧
    factsAct.plaintiffRightsViolated = true := by
  decide

/-- Holds forces every § 100 Abs. 1 Satz 1 condition. -/
theorem holds_requires_all_elements (f : Section100Facts)
    (h : section100Verdict f = StatutoryVerdict.holds) :
    f.challengedActExists = true ∧ f.actUnlawful = true ∧
    f.plaintiffRightsViolated = true := by
  cases f with
  | mk c u r =>
    cases c <;> cases u <;> cases r <;> revert h <;> decide

/-- Silent is reached only when no challenged act exists. -/
theorem silent_requires_no_act (f : Section100Facts)
    (h : section100Verdict f = StatutoryVerdict.silent) :
    f.challengedActExists = false := by
  cases f with
  | mk c u r =>
    cases c <;> cases u <;> cases r <;> revert h <;> decide

end NormVM.Clusters.FgoS100
