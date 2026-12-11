import NormVM.DeonticCore

-- FamFG § 74 Abs. 1 (Verwerfung der Rechtsbeschwerde als unzulässig): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS74

open NormVM.DeonticCore

/-- Conditions of FamFG § 74 Abs. 1 Satz 1 and Satz 2 as Boolean facts about one appeal on points of law. -/
structure Section74Facts where
  /-- Trigger: eine Rechtsbeschwerde liegt dem Rechtsbeschwerdegericht zur Prüfung vor. -/
  rechtsbeschwerdeVorgelegt : Bool
  /-- Satz 1: die Rechtsbeschwerde ist an sich statthaft. -/
  statthaft : Bool
  /-- Satz 1: die Rechtsbeschwerde ist in der gesetzlichen Form und Frist eingelegt. -/
  formUndFristGewahrt : Bool
  /-- Satz 1: die Rechtsbeschwerde ist begründet. -/
  begruendet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no appeal on points of law is before the court;
    Holds when a requirement is missing, so that the appeal is rejected as inadmissible;
    otherwise Negated. -/
def section74Verdict (f : Section74Facts) : StatutoryVerdict :=
  if f.rechtsbeschwerdeVorgelegt then
    (if f.statthaft && f.formUndFristGewahrt && f.begruendet
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- No appeal on points of law before the court: § 74 Abs. 1 is not engaged. -/
def factsSilent : Section74Facts :=
  { rechtsbeschwerdeVorgelegt := false, statthaft := false, formUndFristGewahrt := false,
    begruendet := false }

/-- Appeal before the court, with every requirement met. -/
def factsAllMet : Section74Facts :=
  { rechtsbeschwerdeVorgelegt := true, statthaft := true, formUndFristGewahrt := true,
    begruendet := true }

/-- Appeal before the court, not statthaft; form and deadline and grounds are missing too. -/
def factsAllMissing : Section74Facts :=
  { rechtsbeschwerdeVorgelegt := true, statthaft := false, formUndFristGewahrt := false,
    begruendet := false }

/-- Appeal before the court, only the statthaft requirement is missing. -/
def factsNotStatthaft : Section74Facts :=
  { rechtsbeschwerdeVorgelegt := true, statthaft := false, formUndFristGewahrt := true,
    begruendet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section74Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section74Verdict factsAllMet = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section74Verdict factsAllMissing = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the statthaft requirement from missing to present turns Holds into Negated. -/
theorem boundary_witness :
    section74Verdict factsNotStatthaft = StatutoryVerdict.holds ∧
    section74Verdict factsAllMet = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one missing requirement. -/
theorem holds_requires_trigger_and_defect (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.holds) :
    f.rechtsbeschwerdeVorgelegt = true ∧
    (f.statthaft = false ∨ f.formUndFristGewahrt = false ∨ f.begruendet = false) := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no appeal on points of law is before the court. -/
theorem silent_requires_no_appeal (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.silent) :
    f.rechtsbeschwerdeVorgelegt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS74
