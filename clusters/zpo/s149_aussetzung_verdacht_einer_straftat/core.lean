import NormVM.DeonticCore

-- ZPO § 149 Abs. 2 (Fortsetzung der ausgesetzten Verhandlung auf Antrag): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS149

open NormVM.DeonticCore

/-- Conditions of ZPO § 149 Abs. 2 as Boolean facts about one suspended hearing. -/
structure Section149Facts where
  /-- Trigger: eine Partei beantragt die Fortsetzung der Verhandlung (Satz 1). -/
  antragEinerPartei : Bool
  /-- Satz 1: seit der Aussetzung ist ein Jahr vergangen. -/
  einJahrVergangen : Bool
  /-- Satz 2: gewichtige Gründe für die Aufrechterhaltung der Aussetzung sprechen (Ausnahme). -/
  gewichtigeGruende : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no party has applied; Holds only when one year has passed
    and the weighty-reasons exception is absent; otherwise Negated. -/
def section149Verdict (f : Section149Facts) : StatutoryVerdict :=
  if f.antragEinerPartei then
    (if f.einJahrVergangen && !f.gewichtigeGruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application by a party: Abs. 2 is not engaged. -/
def factsSilent : Section149Facts :=
  { antragEinerPartei := false, einJahrVergangen := false, gewichtigeGruende := false }

/-- Application made, one year passed, no weighty reasons (all conditions met). -/
def factsHolds : Section149Facts :=
  { antragEinerPartei := true, einJahrVergangen := true, gewichtigeGruende := false }

/-- Same as factsHolds, but the one-year period has not yet passed. -/
def factsYearMissing : Section149Facts :=
  { antragEinerPartei := true, einJahrVergangen := false, gewichtigeGruende := false }

/-- Same as factsHolds, but weighty reasons for maintaining the suspension apply. -/
def factsExcepted : Section149Facts :=
  { antragEinerPartei := true, einJahrVergangen := true, gewichtigeGruende := true }

/-- Application made, several conditions failing. -/
def factsMultiFail : Section149Facts :=
  { antragEinerPartei := true, einJahrVergangen := false, gewichtigeGruende := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section149Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section149Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section149Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the one-year condition from present to absent turns Holds into
    Negated. -/
theorem boundary_witness :
    section149Verdict factsHolds = StatutoryVerdict.holds ∧
    section149Verdict factsYearMissing = StatutoryVerdict.negated := by
  decide

/-- Holds forces the application, the passing of one year, and the absence of the exception. -/
theorem holds_requires_all_elements (f : Section149Facts)
    (h : section149Verdict f = StatutoryVerdict.holds) :
    f.antragEinerPartei = true ∧ f.einJahrVergangen = true ∧
    f.gewichtigeGruende = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no party has applied. -/
theorem silent_requires_no_application (f : Section149Facts)
    (h : section149Verdict f = StatutoryVerdict.silent) :
    f.antragEinerPartei = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS149
