import NormVM.DeonticCore

-- FamFG § 138 Abs. 1 Satz 1 (Beiordnung eines Rechtsanwalts in Scheidungssachen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS138

open NormVM.DeonticCore

/-- Conditions of FamFG § 138 Abs. 1 Satz 1 as Boolean facts about one divorce case. -/
structure Section138Facts where
  /-- Trigger: in einer Scheidungssache. -/
  divorceCase : Bool
  /-- Der Antragsgegner ist nicht anwaltlich vertreten. -/
  respondentUnrepresented : Bool
  /-- Die Maßnahme erscheint nach der freien Überzeugung des Gerichts zum Schutz des Beteiligten unabweisbar. -/
  appointmentIndispensable : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the matter is not a Scheidungssache;
    Holds only when the respondent is unrepresented and the appointment is indispensable;
    otherwise Negated. -/
def section138Verdict (f : Section138Facts) : StatutoryVerdict :=
  if f.divorceCase then
    (if f.respondentUnrepresented && f.appointmentIndispensable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a Scheidungssache: § 138 Abs. 1 is not engaged. -/
def factsSilent : Section138Facts :=
  { divorceCase := false, respondentUnrepresented := true, appointmentIndispensable := true }

/-- Scheidungssache, respondent unrepresented, appointment indispensable (all conditions met). -/
def factsHolds : Section138Facts :=
  { divorceCase := true, respondentUnrepresented := true, appointmentIndispensable := true }

/-- Same as factsHolds, but the respondent is represented by a lawyer. -/
def factsRepresented : Section138Facts :=
  { divorceCase := true, respondentUnrepresented := false, appointmentIndispensable := true }

/-- Same as factsHolds, but the court does not consider the appointment indispensable. -/
def factsNotIndispensable : Section138Facts :=
  { divorceCase := true, respondentUnrepresented := true, appointmentIndispensable := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section138Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section138Verdict factsRepresented = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section138Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the indispensability assessment from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section138Verdict factsHolds = StatutoryVerdict.holds ∧
    section138Verdict factsNotIndispensable = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section138Facts)
    (h : section138Verdict f = StatutoryVerdict.holds) :
    f.divorceCase = true ∧ f.respondentUnrepresented = true ∧
    f.appointmentIndispensable = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the matter is not a Scheidungssache. -/
theorem silent_requires_no_divorce (f : Section138Facts)
    (h : section138Verdict f = StatutoryVerdict.silent) :
    f.divorceCase = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS138
