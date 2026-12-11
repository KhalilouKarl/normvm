import NormVM.DeonticCore

-- FamGKG § 21 Abs. 1 Satz 1 und Satz 2 (Kostenschuldner in Antragsverfahren): formal condition test.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamgkgS21

open NormVM.DeonticCore

/-- The three condition elements of FamGKG § 21 Abs. 1 as Boolean facts about one case. -/
structure Famgkg21Facts where
  /-- Trigger: das Verfahren wird nur durch Antrag eingeleitet. -/
  nurDurchAntragEingeleitet : Bool
  /-- Die Person hat das Verfahren des Rechtszugs beantragt. -/
  verfahrenBeantragt : Bool
  /-- Eine Ausnahme nach Satz 2 Nr. 1 bis 4 liegt vor. -/
  ausnahmeNr1Bis4 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when the person applied
    and no exception applies; otherwise Negated. -/
def famgkg21Verdict (f : Famgkg21Facts) : StatutoryVerdict :=
  if f.nurDurchAntragEingeleitet then
    (if f.verfahrenBeantragt && !f.ausnahmeNr1Bis4
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application procedure identified: the rule is not engaged. -/
def factsSilent : Famgkg21Facts :=
  { nurDurchAntragEingeleitet := false, verfahrenBeantragt := false,
    ausnahmeNr1Bis4 := false }

/-- Application procedure, but the person did not apply for it. -/
def factsNotApplicant : Famgkg21Facts :=
  { nurDurchAntragEingeleitet := true, verfahrenBeantragt := false,
    ausnahmeNr1Bis4 := false }

/-- Application procedure, the person applied, no exception applies: all conditions met. -/
def factsHolds : Famgkg21Facts :=
  { nurDurchAntragEingeleitet := true, verfahrenBeantragt := true,
    ausnahmeNr1Bis4 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : famgkg21Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the person did not apply for the procedure. -/
theorem negated_witness : famgkg21Verdict factsNotApplicant = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: application procedure, application made, no exception. -/
theorem holds_witness : famgkg21Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: changing only the exception element from false to true flips Holds to Negated. -/
theorem boundary_witness :
    famgkg21Verdict factsHolds = StatutoryVerdict.holds ∧
    famgkg21Verdict { factsHolds with ausnahmeNr1Bis4 := true } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and the application, and excludes the exception. -/
theorem holds_requires_all_elements (f : Famgkg21Facts)
    (h : famgkg21Verdict f = StatutoryVerdict.holds) :
    f.nurDurchAntragEingeleitet = true ∧ f.verfahrenBeantragt = true ∧
    f.ausnahmeNr1Bis4 = false := by
  cases f with
  | mk n v a =>
    cases n <;> cases v <;> cases a <;> revert h <;> decide

end NormVM.Clusters.FamgkgS21
