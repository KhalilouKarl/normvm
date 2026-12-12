import NormVM.DeonticCore

-- FamFG § 78 Abs. 2 (Beiordnung eines Rechtsanwalts, Vertretung nicht vorgeschrieben): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS78

open NormVM.DeonticCore

/-- Conditions of FamFG § 78 Abs. 2 as Boolean facts about one proceeding. -/
structure Section78Facts where
  /-- Trigger: Vertretung durch einen Rechtsanwalt ist nicht vorgeschrieben. -/
  representationNotMandatory : Bool
  /-- Der Beteiligte hat die Beiordnung auf seinen Antrag beantragt. -/
  applicationFiled : Bool
  /-- Wegen der Schwierigkeit der Sach- und Rechtslage erscheint die Vertretung durch einen Rechtsanwalt erforderlich. -/
  difficultyRequiresLawyer : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when representation by a lawyer is mandatory (Abs. 1 governs)
    or the trigger otherwise fails; Holds only when the application is filed and the difficulty
    condition holds; otherwise Negated. -/
def section78Verdict (f : Section78Facts) : StatutoryVerdict :=
  if f.representationNotMandatory then
    (if f.applicationFiled && f.difficultyRequiresLawyer
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Representation is mandatory: Abs. 2 is not engaged. -/
def factsSilent : Section78Facts :=
  { representationNotMandatory := false, applicationFiled := false, difficultyRequiresLawyer := false }

/-- Representation not mandatory, application filed, difficulty established (all conditions met). -/
def factsHolds : Section78Facts :=
  { representationNotMandatory := true, applicationFiled := true, difficultyRequiresLawyer := true }

/-- Same as factsHolds, but no application was filed. -/
def factsNoApplication : Section78Facts :=
  { representationNotMandatory := true, applicationFiled := false, difficultyRequiresLawyer := true }

/-- Representation not mandatory, neither application nor difficulty. -/
def factsMultiFail : Section78Facts :=
  { representationNotMandatory := true, applicationFiled := false, difficultyRequiresLawyer := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section78Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section78Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section78Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application from filed to not filed turns Holds into Negated. -/
theorem boundary_witness :
    section78Verdict factsHolds = StatutoryVerdict.holds ∧
    section78Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the application and the difficulty condition. -/
theorem holds_requires_all_elements (f : Section78Facts)
    (h : section78Verdict f = StatutoryVerdict.holds) :
    f.representationNotMandatory = true ∧ f.applicationFiled = true ∧
    f.difficultyRequiresLawyer = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when representation by a lawyer is not optional under Abs. 2. -/
theorem silent_requires_not_mandatory (f : Section78Facts)
    (h : section78Verdict f = StatutoryVerdict.silent) :
    f.representationNotMandatory = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS78
