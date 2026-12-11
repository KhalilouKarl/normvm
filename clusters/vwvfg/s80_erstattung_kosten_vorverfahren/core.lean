import NormVM.DeonticCore

-- VwVfG § 80 Abs. 1 Satz 1 (Kostenerstattung bei erfolgreichem Widerspruch): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS80

open NormVM.DeonticCore

/-- Conditions of VwVfG § 80 Abs. 1 Satz 1 and its Verschulden sentence as Boolean facts. -/
structure Section80Facts where
  /-- Trigger: der Widerspruch ist erfolgreich. -/
  widerspruchErfolgreich : Bool
  /-- Die Aufwendungen waren zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendig. -/
  aufwendungenNotwendig : Bool
  /-- Die Aufwendungen sind durch das Verschulden eines Erstattungsberechtigten entstanden. -/
  durchVerschuldenEntstanden : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the objection is not successful (Satz 1 not engaged);
    Holds only when the expenses are necessary and did not arise through fault;
    otherwise Negated. -/
def section80Verdict (f : Section80Facts) : StatutoryVerdict :=
  if f.widerspruchErfolgreich then
    (if f.aufwendungenNotwendig && !f.durchVerschuldenEntstanden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Objection not successful: Satz 1 is not engaged. -/
def factsSilent : Section80Facts :=
  { widerspruchErfolgreich := false, aufwendungenNotwendig := false,
    durchVerschuldenEntstanden := false }

/-- Successful objection, necessary expenses, no fault (all conditions met). -/
def factsHolds : Section80Facts :=
  { widerspruchErfolgreich := true, aufwendungenNotwendig := true,
    durchVerschuldenEntstanden := false }

/-- Same as factsHolds, but the expenses arose through fault. -/
def factsFault : Section80Facts :=
  { widerspruchErfolgreich := true, aufwendungenNotwendig := true,
    durchVerschuldenEntstanden := true }

/-- Successful objection, expenses not necessary, and arose through fault. -/
def factsMultiFail : Section80Facts :=
  { widerspruchErfolgreich := true, aufwendungenNotwendig := false,
    durchVerschuldenEntstanden := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section80Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section80Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section80Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Verschulden element from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section80Verdict factsHolds = StatutoryVerdict.holds ∧
    section80Verdict factsFault = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the necessity of the expenses, and the absence of the Verschulden element. -/
theorem holds_requires_all_elements (f : Section80Facts)
    (h : section80Verdict f = StatutoryVerdict.holds) :
    f.widerspruchErfolgreich = true ∧ f.aufwendungenNotwendig = true ∧
    f.durchVerschuldenEntstanden = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the objection is not successful. -/
theorem silent_requires_no_objection (f : Section80Facts)
    (h : section80Verdict f = StatutoryVerdict.silent) :
    f.widerspruchErfolgreich = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwvfgS80
