import NormVM.DeonticCore

-- ZPO § 246 Abs. 1 (Vertretung durch Prozessbevollmächtigten bei Tod, Verlust der Prozessfähigkeit,
-- Wegfall des gesetzlichen Vertreters, Nachlassverwaltung oder Nacherbfolge): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS246

open NormVM.DeonticCore

/-- Conditions of ZPO § 246 Abs. 1 as Boolean facts about one case. -/
structure Section246Facts where
  /-- Trigger: einer der Fälle des § 246 Abs. 1 (Tod, Verlust der Prozessfähigkeit, Wegfall des
      gesetzlichen Vertreters, Nachlassverwaltung, Nacherbfolge) ist eingetreten. -/
  qualifyingEvent : Bool
  /-- Zu diesem Zeitpunkt fand eine Vertretung durch einen Prozessbevollmächtigten statt. -/
  attorneyRepresented : Bool
  /-- Aussetzung beantragt durch den Bevollmächtigten oder, im Fall des Todes oder der
      Nacherbfolge, durch den Gegner. -/
  applicationMade : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no listed event occurred (norm not engaged);
    Holds only when representation by an attorney and a qualifying application are present;
    otherwise Negated. -/
def section246Verdict (f : Section246Facts) : StatutoryVerdict :=
  if f.qualifyingEvent then
    (if f.attorneyRepresented && f.applicationMade
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No listed event: § 246 is not engaged. -/
def factsSilent : Section246Facts :=
  { qualifyingEvent := false, attorneyRepresented := false, applicationMade := false }

/-- Event with attorney representation and a qualifying application (all conditions met). -/
def factsHolds : Section246Facts :=
  { qualifyingEvent := true, attorneyRepresented := true, applicationMade := true }

/-- Event with representation by an attorney, but no qualifying application. -/
def factsNoApplication : Section246Facts :=
  { qualifyingEvent := true, attorneyRepresented := true, applicationMade := false }

/-- Event without representation by an attorney, and no application. -/
def factsNoAttorney : Section246Facts :=
  { qualifyingEvent := true, attorneyRepresented := false, applicationMade := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section246Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section246Verdict factsNoAttorney = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section246Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the application from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section246Verdict factsHolds = StatutoryVerdict.holds ∧
    section246Verdict factsNoApplication = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 246 Abs. 1. -/
theorem holds_requires_all_elements (f : Section246Facts)
    (h : section246Verdict f = StatutoryVerdict.holds) :
    f.qualifyingEvent = true ∧ f.attorneyRepresented = true ∧ f.applicationMade = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no listed event occurred. -/
theorem silent_requires_no_event (f : Section246Facts)
    (h : section246Verdict f = StatutoryVerdict.silent) :
    f.qualifyingEvent = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS246
