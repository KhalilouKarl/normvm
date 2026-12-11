import NormVM.DeonticCore

-- AktG § 85 Abs. 1 Satz 1 (gerichtliche Bestellung eines fehlenden Vorstandsmitglieds): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AktgS85

open NormVM.DeonticCore

/-- Conditions of AktG § 85 Abs. 1 Satz 1 as Boolean facts about one missing board member. -/
structure Section85Facts where
  /-- Trigger: ein erforderliches Vorstandsmitglied fehlt. -/
  vorstandsmitgliedFehlt : Bool
  /-- In dringenden Fällen. -/
  dringenderFall : Bool
  /-- Auf Antrag eines Beteiligten. -/
  antragEinesBeteiligten : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no required board member is missing;
    Holds only when urgency and an application of a party are both present;
    otherwise Negated. -/
def section85Verdict (f : Section85Facts) : StatutoryVerdict :=
  if f.vorstandsmitgliedFehlt then
    (if f.dringenderFall && f.antragEinesBeteiligten
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No required board member is missing: § 85 Abs. 1 is not engaged. -/
def factsSilent : Section85Facts :=
  { vorstandsmitgliedFehlt := false, dringenderFall := false, antragEinesBeteiligten := false }

/-- Board member missing, urgent, and requested on application of a party (all conditions met). -/
def factsHolds : Section85Facts :=
  { vorstandsmitgliedFehlt := true, dringenderFall := true, antragEinesBeteiligten := true }

/-- Same as factsHolds, but the case is not urgent. -/
def factsNotUrgent : Section85Facts :=
  { vorstandsmitgliedFehlt := true, dringenderFall := false, antragEinesBeteiligten := true }

/-- Board member missing, but neither urgent nor requested by a party. -/
def factsMultiFail : Section85Facts :=
  { vorstandsmitgliedFehlt := true, dringenderFall := false, antragEinesBeteiligten := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section85Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section85Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section85Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the urgency condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section85Verdict factsHolds = StatutoryVerdict.holds ∧
    section85Verdict factsNotUrgent = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section85Facts)
    (h : section85Verdict f = StatutoryVerdict.holds) :
    f.vorstandsmitgliedFehlt = true ∧ f.dringenderFall = true ∧
    f.antragEinesBeteiligten = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no required board member is missing. -/
theorem silent_requires_no_missing_member (f : Section85Facts)
    (h : section85Verdict f = StatutoryVerdict.silent) :
    f.vorstandsmitgliedFehlt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS85
