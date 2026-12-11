import NormVM.DeonticCore

-- EStG § 77 Abs. 1 (Erstattung von Aufwendungen im Vorverfahren, Kindergeld): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS77

open NormVM.DeonticCore

/-- Conditions of EStG § 77 Abs. 1 as Boolean facts about one objection and one expense claim. -/
structure Section77Facts where
  /-- Trigger: Einspruch gegen die Kindergeldfestsetzung erfolgreich, oder nur wegen unbeachtlicher
      Verfahrens- oder Formverletzung ohne Erfolg (Satz 1 und Satz 2). -/
  einspruchErfolgOderUnbeachtlicherVerfahrensfehler : Bool
  /-- Satz 1: Aufwendungen zur zweckentsprechenden Rechtsverfolgung oder Rechtsverteidigung notwendig. -/
  aufwendungenNotwendig : Bool
  /-- Satz 3: Aufwendungen durch Verschulden eines Erstattungsberechtigten (Vertreter zugerechnet) entstanden. -/
  durchVerschuldenEntstanden : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when the trigger holds, the expenses
    were necessary and they did not arise through fault; otherwise Negated. -/
def section77Verdict (f : Section77Facts) : StatutoryVerdict :=
  if f.einspruchErfolgOderUnbeachtlicherVerfahrensfehler then
    (if f.aufwendungenNotwendig && !f.durchVerschuldenEntstanden
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No successful objection and no immaterial procedural error: § 77 Abs. 1 is not engaged. -/
def factsSilent : Section77Facts :=
  { einspruchErfolgOderUnbeachtlicherVerfahrensfehler := false, aufwendungenNotwendig := false,
    durchVerschuldenEntstanden := false }

/-- Successful objection, necessary expenses, no fault (all conditions met). -/
def factsHolds : Section77Facts :=
  { einspruchErfolgOderUnbeachtlicherVerfahrensfehler := true, aufwendungenNotwendig := true,
    durchVerschuldenEntstanden := false }

/-- Successful objection, expenses arose through fault, and the expenses were not necessary. -/
def factsMultiFail : Section77Facts :=
  { einspruchErfolgOderUnbeachtlicherVerfahrensfehler := true, aufwendungenNotwendig := false,
    durchVerschuldenEntstanden := true }

/-- Same as factsHolds, but the expenses were not necessary (only this element differs). -/
def factsNotNecessary : Section77Facts :=
  { einspruchErfolgOderUnbeachtlicherVerfahrensfehler := true, aufwendungenNotwendig := false,
    durchVerschuldenEntstanden := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section77Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section77Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section77Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the necessity of the expenses from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section77Verdict factsHolds = StatutoryVerdict.holds ∧
    section77Verdict factsNotNecessary = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the necessity of the expenses and the absence of fault. -/
theorem holds_requires_all_elements (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.holds) :
    f.einspruchErfolgOderUnbeachtlicherVerfahrensfehler = true ∧
    f.aufwendungenNotwendig = true ∧
    f.durchVerschuldenEntstanden = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section77Facts)
    (h : section77Verdict f = StatutoryVerdict.silent) :
    f.einspruchErfolgOderUnbeachtlicherVerfahrensfehler = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS77
