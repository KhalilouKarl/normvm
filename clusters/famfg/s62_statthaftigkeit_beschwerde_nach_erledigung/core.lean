import NormVM.DeonticCore

-- FamFG § 62 Abs. 1 (Statthaftigkeit der Beschwerde nach Erledigung der Hauptsache): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS62

open NormVM.DeonticCore

/-- Conditions of FamFG § 62 Abs. 1 as Boolean facts about one appeal. -/
structure Section62Facts where
  /-- Trigger: die angefochtene Entscheidung hat sich in der Hauptsache erledigt. -/
  erledigtHauptsache : Bool
  /-- Die Feststellung wird auf Antrag ausgesprochen. -/
  aufAntrag : Bool
  /-- Der Beschwerdeführer hat ein berechtigtes Interesse an der Feststellung. -/
  berechtigtesInteresse : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the main matter is not settled;
    Holds only when the application and the legitimate interest are both present;
    otherwise Negated. -/
def section62Verdict (f : Section62Facts) : StatutoryVerdict :=
  if f.erledigtHauptsache then
    (if f.aufAntrag && f.berechtigtesInteresse
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Main matter not settled: § 62 Abs. 1 is not engaged. -/
def factsSilent : Section62Facts :=
  { erledigtHauptsache := false, aufAntrag := false, berechtigtesInteresse := false }

/-- Main matter settled, application made, legitimate interest present (all conditions met). -/
def factsHolds : Section62Facts :=
  { erledigtHauptsache := true, aufAntrag := true, berechtigtesInteresse := true }

/-- Same as factsHolds, but no legitimate interest in the finding. -/
def factsNoInterest : Section62Facts :=
  { erledigtHauptsache := true, aufAntrag := true, berechtigtesInteresse := false }

/-- Main matter settled, but no application and no legitimate interest. -/
def factsMultiFail : Section62Facts :=
  { erledigtHauptsache := true, aufAntrag := false, berechtigtesInteresse := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section62Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section62Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section62Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the legitimate interest from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section62Verdict factsHolds = StatutoryVerdict.holds ∧
    section62Verdict factsNoInterest = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.holds) :
    f.erledigtHauptsache = true ∧ f.aufAntrag = true ∧ f.berechtigtesInteresse = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the main matter is not settled. -/
theorem silent_requires_no_settlement (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.silent) :
    f.erledigtHauptsache = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS62
