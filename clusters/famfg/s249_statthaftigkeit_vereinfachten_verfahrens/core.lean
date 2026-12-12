import NormVM.DeonticCore

-- FamFG § 249 Abs. 1 (Festsetzung des Kindesunterhalts im vereinfachten Verfahren): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS249

open NormVM.DeonticCore

/-- Conditions of FamFG § 249 Abs. 1 as Boolean facts about one maintenance matter. -/
structure Section249Facts where
  /-- Trigger: Auf Antrag. -/
  antragGestellt : Bool
  /-- Das Kind ist minderjährig. -/
  kindMinderjaehrig : Bool
  /-- Das Kind lebt mit dem in Anspruch genommenen Elternteil nicht in einem Haushalt. -/
  nichtImSelbenHaushalt : Bool
  /-- Der Unterhalt vor Berücksichtigung der Leistungen übersteigt nicht das 1,2fache des Mindestunterhalts. -/
  unterhaltBis12Mindestunterhalt : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is made; Holds only when every condition
    of Abs. 1 holds; otherwise Negated. -/
def section249Verdict (f : Section249Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if f.kindMinderjaehrig && f.nichtImSelbenHaushalt && f.unterhaltBis12Mindestunterhalt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application: § 249 Abs. 1 is not engaged. -/
def factsSilent : Section249Facts :=
  { antragGestellt := false, kindMinderjaehrig := false, nichtImSelbenHaushalt := false,
    unterhaltBis12Mindestunterhalt := false }

/-- Application made and all conditions of Abs. 1 met. -/
def factsHolds : Section249Facts :=
  { antragGestellt := true, kindMinderjaehrig := true, nichtImSelbenHaushalt := true,
    unterhaltBis12Mindestunterhalt := true }

/-- Same as factsHolds, but the maintenance exceeds 1.2 times the Mindestunterhalt. -/
def factsExceeds : Section249Facts :=
  { antragGestellt := true, kindMinderjaehrig := true, nichtImSelbenHaushalt := true,
    unterhaltBis12Mindestunterhalt := false }

/-- Application made with several conditions failing. -/
def factsMultiFail : Section249Facts :=
  { antragGestellt := true, kindMinderjaehrig := false, nichtImSelbenHaushalt := true,
    unterhaltBis12Mindestunterhalt := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section249Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section249Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section249Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the 1.2-fold Mindestunterhalt condition from satisfied to unsatisfied
    turns Holds into Negated. -/
theorem boundary_witness :
    section249Verdict factsHolds = StatutoryVerdict.holds ∧
    section249Verdict factsExceeds = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application and every condition of Abs. 1. -/
theorem holds_requires_all_elements (f : Section249Facts)
    (h : section249Verdict f = StatutoryVerdict.holds) :
    f.antragGestellt = true ∧ f.kindMinderjaehrig = true ∧
    f.nichtImSelbenHaushalt = true ∧ f.unterhaltBis12Mindestunterhalt = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no application has been made. -/
theorem silent_requires_no_application (f : Section249Facts)
    (h : section249Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.FamfgS249
