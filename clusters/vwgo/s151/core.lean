import NormVM.DeonticCore

-- VwGO § 151 (Antrag auf Entscheidung des Gerichts gegen Entscheidungen des beauftragten
-- oder ersuchten Richters oder des Urkundsbeamten): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS151

open NormVM.DeonticCore

/-- Conditions of VwGO § 151 as Boolean facts about one decision and one application. -/
structure Section151Facts where
  /-- Trigger: die Entscheidung ist eine des beauftragten oder ersuchten Richters oder des
      Urkundsbeamten. -/
  decisionByDelegate : Bool
  /-- Innerhalb von zwei Wochen nach Bekanntgabe. -/
  withinDeadline : Bool
  /-- Schriftlich oder zu Protokoll des Urkundsbeamten der Geschäftsstelle. -/
  filedInForm : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the decision is not one of the delegated judge or the
    clerk; Holds only when the deadline and the form condition are both met; otherwise Negated. -/
def section151Verdict (f : Section151Facts) : StatutoryVerdict :=
  if f.decisionByDelegate then
    (if f.withinDeadline && f.filedInForm then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Not a decision of the delegated judge or the clerk: § 151 is not engaged. -/
def factsSilent : Section151Facts :=
  { decisionByDelegate := false, withinDeadline := false, filedInForm := false }

/-- Decision of the delegated judge or the clerk, application within the deadline and in form. -/
def factsHolds : Section151Facts :=
  { decisionByDelegate := true, withinDeadline := true, filedInForm := true }

/-- Same decision, but the application is not made within the deadline. -/
def factsLate : Section151Facts :=
  { decisionByDelegate := true, withinDeadline := false, filedInForm := true }

/-- Decision of the delegated judge or the clerk, deadline and form both missed. -/
def factsMultiFail : Section151Facts :=
  { decisionByDelegate := true, withinDeadline := false, filedInForm := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section151Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section151Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section151Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the deadline element from met to missed turns Holds into Negated. -/
theorem boundary_witness :
    section151Verdict factsHolds = StatutoryVerdict.holds ∧
    section151Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and both conditions of § 151. -/
theorem holds_requires_all_elements (f : Section151Facts)
    (h : section151Verdict f = StatutoryVerdict.holds) :
    f.decisionByDelegate = true ∧ f.withinDeadline = true ∧ f.filedInForm = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the decision is not one of the delegated judge or the clerk. -/
theorem silent_requires_no_trigger (f : Section151Facts)
    (h : section151Verdict f = StatutoryVerdict.silent) :
    f.decisionByDelegate = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS151
