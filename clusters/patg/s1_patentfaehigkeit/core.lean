import NormVM.DeonticCore

-- PatG § 1 Abs. 1 (Patentfähigkeit): grant conditions for patents.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PatgS1Patentfaehigkeit

open NormVM.DeonticCore

/-- Boolean facts about one subject matter under PatG § 1 Abs. 1 Satz 1. -/
structure PatgS1Facts where
  /-- E1: Erfindung auf einem Gebiet der Technik (scope gate). -/
  technicalField : Bool
  /-- E2: die Erfindung ist neu. -/
  novel : Bool
  /-- E3: die Erfindung beruht auf einer erfinderischen Tätigkeit. -/
  inventiveStep : Bool
  /-- E4: die Erfindung ist gewerblich anwendbar. -/
  industriallyApplicable : Bool
  deriving DecidableEq, Repr

/-- Number of the three grant criteria E2 to E4 that hold (0 to 3). -/
def PatgS1Facts.criteriaCount (f : PatgS1Facts) : Nat :=
  cond f.novel 1 0 + cond f.inventiveStep 1 0 + cond f.industriallyApplicable 1 0

/-- Three-valued verdict. Silent outside the technical field; Holds only when
    all three grant criteria hold; otherwise Negated. -/
def patgS1Verdict (f : PatgS1Facts) : StatutoryVerdict :=
  if f.technicalField then
    (if f.novel && f.inventiveStep && f.industriallyApplicable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Subject matter outside the fields of technology: the sentence is not engaged. -/
def factsOutsideTechnology : PatgS1Facts :=
  { technicalField := false, novel := true, inventiveStep := true,
    industriallyApplicable := true }

/-- Technical invention that is novel and industrially applicable but lacks an inventive step (2 of 3). -/
def factsNoInventiveStep : PatgS1Facts :=
  { technicalField := true, novel := true, inventiveStep := false,
    industriallyApplicable := true }

/-- Technical invention meeting all three grant criteria (3 of 3). -/
def factsPatentable : PatgS1Facts :=
  { technicalField := true, novel := true, inventiveStep := true,
    industriallyApplicable := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : patgS1Verdict factsOutsideTechnology = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: no inventive step. -/
theorem negated_witness : patgS1Verdict factsNoInventiveStep = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all grant criteria met. -/
theorem holds_witness : patgS1Verdict factsPatentable = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 2 versus 3 satisfied criteria: adding an inventive step
    flips Negated to Holds. -/
theorem boundary_witness :
    factsNoInventiveStep.criteriaCount = 2 ∧ factsPatentable.criteriaCount = 3 ∧
    patgS1Verdict factsNoInventiveStep = StatutoryVerdict.negated ∧
    patgS1Verdict factsPatentable = StatutoryVerdict.holds ∧
    factsPatentable.criteriaCount = factsNoInventiveStep.criteriaCount + 1 := by
  decide

/-- Holds forces the scope gate and every grant criterion. -/
theorem holds_requires_all_criteria (f : PatgS1Facts)
    (h : patgS1Verdict f = StatutoryVerdict.holds) :
    f.technicalField = true ∧ f.novel = true ∧ f.inventiveStep = true ∧
    f.industriallyApplicable = true := by
  cases f with
  | mk t n i g =>
    cases t <;> cases n <;> cases i <;> cases g <;> revert h <;> decide

/-- Silent is reached only when the technical-field gate fails. -/
theorem silent_requires_no_technical_field (f : PatgS1Facts)
    (h : patgS1Verdict f = StatutoryVerdict.silent) :
    f.technicalField = false := by
  cases f with
  | mk t n i g =>
    cases t <;> cases n <;> cases i <;> cases g <;> revert h <;> decide

end NormVM.Clusters.PatgS1Patentfaehigkeit
