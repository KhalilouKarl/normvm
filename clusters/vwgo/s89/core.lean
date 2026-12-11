import NormVM.DeonticCore

-- VwGO § 89 Abs. 1 (Widerklage bei dem Gericht der Klage): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS89

open NormVM.DeonticCore

/-- Conditions of VwGO § 89 Abs. 1 as Boolean facts about one counterclaim. -/
structure Section89Facts where
  /-- Trigger: eine Widerklage wird bei dem Gericht der Klage erhoben. -/
  counterclaimAtCourtOfAction : Bool
  /-- Satz 1: der Gegenanspruch hängt mit dem Anspruch der Klage oder den Verteidigungsmitteln zusammen. -/
  counterclaimConnected : Bool
  /-- Satz 2: in den Fällen des § 52 Nr. 1 ist für die Klage wegen des Gegenanspruchs ein anderes Gericht zuständig. -/
  otherCourtUnder52Nr1 : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no counterclaim is brought at the court of the action;
    Holds only when the counterclaim is connected and the Satz 2 exception is absent;
    otherwise Negated. -/
def section89Verdict (f : Section89Facts) : StatutoryVerdict :=
  if f.counterclaimAtCourtOfAction then
    (if f.counterclaimConnected && !f.otherCourtUnder52Nr1
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No counterclaim at the court of the action: § 89 Abs. 1 is not engaged. -/
def factsSilent : Section89Facts :=
  { counterclaimAtCourtOfAction := false, counterclaimConnected := false,
    otherCourtUnder52Nr1 := false }

/-- Counterclaim at the court of the action, connected, no exception (all conditions met). -/
def factsHolds : Section89Facts :=
  { counterclaimAtCourtOfAction := true, counterclaimConnected := true,
    otherCourtUnder52Nr1 := false }

/-- Same as factsHolds, but the Satz 2 exception (§ 52 Nr. 1, other court competent) applies. -/
def factsExcluded : Section89Facts :=
  { counterclaimAtCourtOfAction := true, counterclaimConnected := true,
    otherCourtUnder52Nr1 := true }

/-- Counterclaim at the court of the action, not connected, no exception. -/
def factsNotConnected : Section89Facts :=
  { counterclaimAtCourtOfAction := true, counterclaimConnected := false,
    otherCourtUnder52Nr1 := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section89Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section89Verdict factsNotConnected = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section89Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the Satz 2 exception from absent to present turns Holds into Negated. -/
theorem boundary_witness :
    section89Verdict factsHolds = StatutoryVerdict.holds ∧
    section89Verdict factsExcluded = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger, the connection, and the absence of the Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section89Facts)
    (h : section89Verdict f = StatutoryVerdict.holds) :
    f.counterclaimAtCourtOfAction = true ∧ f.counterclaimConnected = true ∧
    f.otherCourtUnder52Nr1 = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no counterclaim is brought at the court of the action. -/
theorem silent_requires_no_trigger (f : Section89Facts)
    (h : section89Verdict f = StatutoryVerdict.silent) :
    f.counterclaimAtCourtOfAction = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS89
