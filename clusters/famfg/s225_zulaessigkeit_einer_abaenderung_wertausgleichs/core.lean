import NormVM.DeonticCore

-- FamFG § 225 Abs. 2 (Abänderung des Wertausgleichs bei nachträglichen Veränderungen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS225

open NormVM.DeonticCore

/-- Conditions of FamFG § 225 Abs. 2 as Boolean facts about one entitlement. -/
structure Section225Facts where
  /-- Trigger: rechtliche oder tatsächliche Veränderung nach dem Ende der Ehezeit. -/
  changeAfterEhezeit : Bool
  /-- Die Veränderung wirkt auf den Ausgleichswert eines Anrechts zurück. -/
  affectsAusgleichswert : Bool
  /-- Die Veränderung führt zu einer wesentlichen Wertänderung. -/
  materialValueChange : Bool
  /-- Auf Antrag. -/
  onApplication : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no change after the Ehezeit exists;
    Holds only when every further condition holds; otherwise Negated. -/
def section225Verdict (f : Section225Facts) : StatutoryVerdict :=
  if f.changeAfterEhezeit then
    (if f.affectsAusgleichswert && f.materialValueChange && f.onApplication
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No change after the Ehezeit: Abs. 2 is not engaged. -/
def factsSilent : Section225Facts :=
  { changeAfterEhezeit := false, affectsAusgleichswert := false,
    materialValueChange := false, onApplication := false }

/-- Change after the Ehezeit with all conditions met. -/
def factsHolds : Section225Facts :=
  { changeAfterEhezeit := true, affectsAusgleichswert := true,
    materialValueChange := true, onApplication := true }

/-- Same as factsHolds, but no application has been made. -/
def factsNoApplication : Section225Facts :=
  { changeAfterEhezeit := true, affectsAusgleichswert := true,
    materialValueChange := true, onApplication := false }

/-- Change after the Ehezeit with several conditions failing. -/
def factsMultiFail : Section225Facts :=
  { changeAfterEhezeit := true, affectsAusgleichswert := false,
    materialValueChange := false, onApplication := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section225Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section225Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section225Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section225Verdict factsHolds = StatutoryVerdict.holds ∧
    section225Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and every further condition of Abs. 2. -/
theorem holds_requires_all_elements (f : Section225Facts)
    (h : section225Verdict f = StatutoryVerdict.holds) :
    f.changeAfterEhezeit = true ∧ f.affectsAusgleichswert = true ∧
    f.materialValueChange = true ∧ f.onApplication = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no change after the Ehezeit exists. -/
theorem silent_requires_no_change (f : Section225Facts)
    (h : section225Verdict f = StatutoryVerdict.silent) :
    f.changeAfterEhezeit = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS225
