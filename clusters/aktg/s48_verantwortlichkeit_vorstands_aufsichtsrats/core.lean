import NormVM.DeonticCore

-- AktG § 48 Satz 1 (Verantwortlichkeit der Gründungsorgane): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS48

open NormVM.DeonticCore

/-- Conditions of AktG § 48 Satz 1 as Boolean facts about one founding-phase breach. -/
structure Section48Facts where
  /-- Trigger: ein Mitglied verletzt bei der Gründung seine Pflichten. -/
  foundingDutyBreach : Bool
  /-- Die Person ist Mitglied des Vorstands oder des Aufsichtsrats. -/
  organMember : Bool
  /-- Aus der Pflichtverletzung entsteht der Gesellschaft ein Schaden. -/
  damageCaused : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no founding duty breach is at issue;
    Holds only when the person is an organ member and damage results;
    otherwise Negated. -/
def section48Verdict (f : Section48Facts) : StatutoryVerdict :=
  if f.foundingDutyBreach then
    (if f.organMember && f.damageCaused then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No breach during the founding: § 48 Satz 1 is not engaged. -/
def factsSilent : Section48Facts :=
  { foundingDutyBreach := false, organMember := false, damageCaused := false }

/-- Organ member breaches a founding duty and damage results (all conditions met). -/
def factsHolds : Section48Facts :=
  { foundingDutyBreach := true, organMember := true, damageCaused := true }

/-- Breach during the founding, but the person is not an organ member and no damage results. -/
def factsMultiFail : Section48Facts :=
  { foundingDutyBreach := true, organMember := false, damageCaused := false }

/-- Same as factsHolds, but the breach causes no damage to the company. -/
def factsNoDamage : Section48Facts :=
  { foundingDutyBreach := true, organMember := true, damageCaused := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section48Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section48Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section48Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the damage element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section48Verdict factsHolds = StatutoryVerdict.holds ∧
    section48Verdict factsNoDamage = StatutoryVerdict.negated := by
  decide

/-- Holds forces the breach, the organ membership and the damage. -/
theorem holds_requires_all_elements (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.holds) :
    f.foundingDutyBreach = true ∧ f.organMember = true ∧ f.damageCaused = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no founding duty breach is at issue. -/
theorem silent_requires_no_breach (f : Section48Facts)
    (h : section48Verdict f = StatutoryVerdict.silent) :
    f.foundingDutyBreach = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS48
