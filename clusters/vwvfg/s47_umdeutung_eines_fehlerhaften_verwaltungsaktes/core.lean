import NormVM.DeonticCore

-- VwVfG § 47 Abs. 1 (Umdeutung eines fehlerhaften Verwaltungsaktes): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS47

open NormVM.DeonticCore

/-- Conditions of VwVfG § 47 Abs. 1 as Boolean facts about one conversion question. -/
structure Section47Facts where
  /-- Trigger: ein fehlerhafter Verwaltungsakt liegt vor. -/
  defectiveAct : Bool
  /-- Der andere Verwaltungsakt ist auf das gleiche Ziel gerichtet. -/
  sameObjective : Bool
  /-- Die erlassende Behörde hätte den anderen Verwaltungsakt in der geschehenen Verfahrensweise und Form rechtmäßig erlassen können. -/
  lawfulFormAndProcedure : Bool
  /-- Die Voraussetzungen für dessen Erlass sind erfüllt. -/
  replacementRequirementsMet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no defective act exists; Holds only when every
    condition of Abs. 1 holds; otherwise Negated. -/
def section47Verdict (f : Section47Facts) : StatutoryVerdict :=
  if f.defectiveAct then
    (if f.sameObjective && f.lawfulFormAndProcedure && f.replacementRequirementsMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No defective administrative act: § 47 Abs. 1 is not engaged. -/
def factsSilent : Section47Facts :=
  { defectiveAct := false, sameObjective := false, lawfulFormAndProcedure := false,
    replacementRequirementsMet := false }

/-- Defective act with all conditions of Abs. 1 met. -/
def factsHolds : Section47Facts :=
  { defectiveAct := true, sameObjective := true, lawfulFormAndProcedure := true,
    replacementRequirementsMet := true }

/-- Defective act, but the other act is not directed at the same objective. -/
def factsSameObjectiveFails : Section47Facts :=
  { defectiveAct := true, sameObjective := false, lawfulFormAndProcedure := true,
    replacementRequirementsMet := true }

/-- Defective act with several conditions failing. -/
def factsMultiFail : Section47Facts :=
  { defectiveAct := true, sameObjective := false, lawfulFormAndProcedure := false,
    replacementRequirementsMet := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section47Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section47Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section47Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the same-objective condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section47Verdict factsHolds = StatutoryVerdict.holds ∧
    section47Verdict factsSameObjectiveFails = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.holds) :
    f.defectiveAct = true ∧ f.sameObjective = true ∧
    f.lawfulFormAndProcedure = true ∧ f.replacementRequirementsMet = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no defective administrative act exists. -/
theorem silent_requires_no_defective_act (f : Section47Facts)
    (h : section47Verdict f = StatutoryVerdict.silent) :
    f.defectiveAct = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.VwvfgS47
