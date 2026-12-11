import NormVM.DeonticCore

-- FamFG § 54 Abs. 2 (erneute Entscheidung nach Entscheidung ohne mündliche Verhandlung): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS54

open NormVM.DeonticCore

/-- Conditions of FamFG § 54 Abs. 2 as Boolean facts about one decision. -/
structure Section54Facts where
  /-- Trigger: die Entscheidung ist ohne mündliche Verhandlung ergangen. -/
  ohneMuendlicheVerhandlung : Bool
  /-- Die Entscheidung ist in einer Familiensache ergangen. -/
  familiensache : Bool
  /-- Auf Antrag: es ist Antrag auf Entscheidung auf Grund mündlicher Verhandlung gestellt. -/
  antragGestellt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the decision was not issued without oral hearing;
    Holds only when the decision is a Familiensache decision and an application was made;
    otherwise Negated. -/
def section54Verdict (f : Section54Facts) : StatutoryVerdict :=
  if f.ohneMuendlicheVerhandlung then
    (if f.familiensache && f.antragGestellt then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Decision not issued without oral hearing: § 54 Abs. 2 is not engaged. -/
def factsSilent : Section54Facts :=
  { ohneMuendlicheVerhandlung := false, familiensache := false, antragGestellt := false }

/-- Familiensache decision issued without oral hearing, application made (all conditions met). -/
def factsHolds : Section54Facts :=
  { ohneMuendlicheVerhandlung := true, familiensache := true, antragGestellt := true }

/-- Same as factsHolds, but no application was made. -/
def factsNoApplication : Section54Facts :=
  { ohneMuendlicheVerhandlung := true, familiensache := true, antragGestellt := false }

/-- Trigger present, neither Familiensache nor application. -/
def factsMultiFail : Section54Facts :=
  { ohneMuendlicheVerhandlung := true, familiensache := false, antragGestellt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section54Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section54Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section54Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section54Verdict factsHolds = StatutoryVerdict.holds ∧
    section54Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2. -/
theorem holds_requires_all_elements (f : Section54Facts)
    (h : section54Verdict f = StatutoryVerdict.holds) :
    f.ohneMuendlicheVerhandlung = true ∧ f.familiensache = true ∧
    f.antragGestellt = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the decision was not issued without oral hearing. -/
theorem silent_requires_no_trigger (f : Section54Facts)
    (h : section54Verdict f = StatutoryVerdict.silent) :
    f.ohneMuendlicheVerhandlung = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS54
