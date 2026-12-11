import NormVM.DeonticCore

-- FamFG § 68 Abs. 2 (Prüfung der Beschwerde durch das Beschwerdegericht): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS68

open NormVM.DeonticCore

/-- Conditions of FamFG § 68 Abs. 2 Satz 1 as Boolean facts about one appeal. -/
structure Section68Facts where
  /-- Trigger: das Beschwerdegericht hat die Beschwerde zu prüfen. -/
  beschwerdeVorgelegt : Bool
  /-- Satz 1: die Beschwerde ist an sich statthaft. -/
  statthaft : Bool
  /-- Satz 1: die Beschwerde ist in der gesetzlichen Form eingelegt. -/
  gesetzlicheForm : Bool
  /-- Satz 1: die Beschwerde ist in der gesetzlichen Frist eingelegt. -/
  gesetzlicheFrist : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the appeal is not before the appellate court for review;
    Holds (the appeal is rejected as inadmissible) when at least one requirement is missing;
    otherwise Negated. -/
def section68Verdict (f : Section68Facts) : StatutoryVerdict :=
  if f.beschwerdeVorgelegt then
    (if f.statthaft && f.gesetzlicheForm && f.gesetzlicheFrist
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Appeal not before the appellate court: § 68 Abs. 2 is not engaged. -/
def factsSilent : Section68Facts :=
  { beschwerdeVorgelegt := false, statthaft := false, gesetzlicheForm := false,
    gesetzlicheFrist := false }

/-- Appeal under review, all three requirements met: the appeal is not rejected. -/
def factsNegated : Section68Facts :=
  { beschwerdeVorgelegt := true, statthaft := true, gesetzlicheForm := true,
    gesetzlicheFrist := true }

/-- Appeal under review, not admissible in principle (statthaft missing): rejection applies. -/
def factsHolds : Section68Facts :=
  { beschwerdeVorgelegt := true, statthaft := false, gesetzlicheForm := true,
    gesetzlicheFrist := true }

/-- Appeal under review, filed out of time and in the wrong form: rejection applies. -/
def factsMultiFail : Section68Facts :=
  { beschwerdeVorgelegt := true, statthaft := true, gesetzlicheForm := false,
    gesetzlicheFrist := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section68Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section68Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section68Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the statthaft requirement from present to absent turns
    Negated into Holds. -/
theorem boundary_witness :
    section68Verdict factsNegated = StatutoryVerdict.negated ∧
    section68Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger and at least one missing requirement of Abs. 2 Satz 1. -/
theorem holds_requires_defect (f : Section68Facts)
    (h : section68Verdict f = StatutoryVerdict.holds) :
    f.beschwerdeVorgelegt = true ∧
    (f.statthaft = false ∨ f.gesetzlicheForm = false ∨ f.gesetzlicheFrist = false) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when the appeal is not before the appellate court. -/
theorem silent_requires_no_review (f : Section68Facts)
    (h : section68Verdict f = StatutoryVerdict.silent) :
    f.beschwerdeVorgelegt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS68
