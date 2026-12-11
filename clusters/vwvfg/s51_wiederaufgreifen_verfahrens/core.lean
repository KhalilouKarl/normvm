import NormVM.DeonticCore

-- VwVfG § 51 Abs. 1 (Wiederaufgreifen des Verfahrens): elements and verdict.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwvfgS51

open NormVM.DeonticCore

/-- The five elements of VwVfG § 51 Abs. 1 as Boolean facts about one request. -/
structure Section51Facts where
  /-- Antrag des Betroffenen (trigger). -/
  antragDesBetroffenen : Bool
  /-- Unanfechtbarer Verwaltungsakt. -/
  unanfechtbarerVa : Bool
  /-- Nr. 1: Sach- oder Rechtslage nachträglich zugunsten des Betroffenen geändert. -/
  sachOderRechtslageZugunsten : Bool
  /-- Nr. 2: neue Beweismittel, die eine günstigere Entscheidung herbeigeführt hätten. -/
  neueBeweismittelGuenstiger : Bool
  /-- Nr. 3: Wiederaufnahmegründe entsprechend § 580 ZPO. -/
  wiederaufnahmegrundZpo : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 51 Abs. 1 verdict. Silent without an application;
    Holds when the act is unanfechtbar and at least one of Nr. 1 to Nr. 3 holds;
    otherwise Negated. -/
def section51Verdict (f : Section51Facts) : StatutoryVerdict :=
  if f.antragDesBetroffenen then
    (if f.unanfechtbarerVa &&
        (f.sachOderRechtslageZugunsten || f.neueBeweismittelGuenstiger || f.wiederaufnahmegrundZpo)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application by the affected person: § 51 is not engaged. -/
def factsSilent : Section51Facts :=
  { antragDesBetroffenen := false, unanfechtbarerVa := true,
    sachOderRechtslageZugunsten := true, neueBeweismittelGuenstiger := false,
    wiederaufnahmegrundZpo := false }

/-- Application made, act unanfechtbar, but no ground of Nr. 1 to Nr. 3. -/
def factsNoGround : Section51Facts :=
  { antragDesBetroffenen := true, unanfechtbarerVa := true,
    sachOderRechtslageZugunsten := false, neueBeweismittelGuenstiger := false,
    wiederaufnahmegrundZpo := false }

/-- Application made, act unanfechtbar, Nr. 1 holds. -/
def factsHolds : Section51Facts :=
  { antragDesBetroffenen := true, unanfechtbarerVa := true,
    sachOderRechtslageZugunsten := true, neueBeweismittelGuenstiger := false,
    wiederaufnahmegrundZpo := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section51Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an application without any ground of Nr. 1 to Nr. 3. -/
theorem negated_witness : section51Verdict factsNoGround = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an application with the changed situation of Nr. 1. -/
theorem holds_witness : section51Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: adding one ground of Nr. 1 flips Negated to Holds. -/
theorem boundary_witness :
    section51Verdict factsNoGround = StatutoryVerdict.negated ∧
    section51Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary on the trigger: removing the application flips Holds to Silent. -/
theorem trigger_boundary_witness :
    section51Verdict { factsHolds with antragDesBetroffenen := false } = StatutoryVerdict.silent := by
  decide

/-- Holds forces the application, the unanfechtbarer Verwaltungsakt and at least one ground of Nr. 1 to Nr. 3. -/
theorem holds_requires_each_element (f : Section51Facts)
    (h : section51Verdict f = StatutoryVerdict.holds) :
    f.antragDesBetroffenen = true ∧ f.unanfechtbarerVa = true ∧
    (f.sachOderRechtslageZugunsten || f.neueBeweismittelGuenstiger || f.wiederaufnahmegrundZpo) = true := by
  cases f with
  | mk a u s n w =>
    cases a <;> cases u <;> cases s <;> cases n <;> cases w <;> revert h <;> decide

/-- Silent is reached only without an application. -/
theorem silent_requires_no_application (f : Section51Facts)
    (h : section51Verdict f = StatutoryVerdict.silent) :
    f.antragDesBetroffenen = false := by
  cases f with
  | mk a u s n w =>
    cases a <;> cases u <;> cases s <;> cases n <;> cases w <;> revert h <;> decide

end NormVM.Clusters.VwvfgS51
