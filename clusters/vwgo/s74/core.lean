import NormVM.DeonticCore

-- VwGO § 74 Abs. 2 (Verpflichtungsklage; Klagefrist entsprechend Abs. 1): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS74

open NormVM.DeonticCore

/-- Conditions of VwGO § 74 Abs. 2 as Boolean facts about one action. -/
structure Section74Facts where
  /-- Trigger: die Verpflichtungsklage ist erhoben. -/
  verpflichtungsklageErhoben : Bool
  /-- Abs. 2: der Antrag auf Vornahme des Verwaltungsakts ist abgelehnt worden. -/
  antragAufVornahmeAbgelehnt : Bool
  /-- Abs. 2 in Verbindung mit Abs. 1 entsprechend: innerhalb eines Monats erhoben. -/
  innerhalbEinesMonats : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Verpflichtungsklage is brought;
    Holds only when the application was rejected and the one-month period is met;
    otherwise Negated. -/
def section74Verdict (f : Section74Facts) : StatutoryVerdict :=
  if f.verpflichtungsklageErhoben then
    (if f.antragAufVornahmeAbgelehnt && f.innerhalbEinesMonats
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Verpflichtungsklage: § 74 Abs. 2 is not engaged. -/
def factsSilent : Section74Facts :=
  { verpflichtungsklageErhoben := false, antragAufVornahmeAbgelehnt := false,
    innerhalbEinesMonats := false }

/-- Action brought, application rejected, action brought within the period (all conditions met). -/
def factsHolds : Section74Facts :=
  { verpflichtungsklageErhoben := true, antragAufVornahmeAbgelehnt := true,
    innerhalbEinesMonats := true }

/-- Same as factsHolds, but the one-month period is not met. -/
def factsLate : Section74Facts :=
  { verpflichtungsklageErhoben := true, antragAufVornahmeAbgelehnt := true,
    innerhalbEinesMonats := false }

/-- Action brought, but no rejected application and the period not met. -/
def factsMultiFail : Section74Facts :=
  { verpflichtungsklageErhoben := true, antragAufVornahmeAbgelehnt := false,
    innerhalbEinesMonats := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section74Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section74Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section74Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the one-month element from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section74Verdict factsHolds = StatutoryVerdict.holds ∧
    section74Verdict factsLate = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 2 (trigger, rejected application, period met). -/
theorem holds_requires_all_elements (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.holds) :
    f.verpflichtungsklageErhoben = true ∧ f.antragAufVornahmeAbgelehnt = true ∧
    f.innerhalbEinesMonats = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Verpflichtungsklage is brought. -/
theorem silent_requires_no_action (f : Section74Facts)
    (h : section74Verdict f = StatutoryVerdict.silent) :
    f.verpflichtungsklageErhoben = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS74
