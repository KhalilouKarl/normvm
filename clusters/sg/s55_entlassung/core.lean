import NormVM.DeonticCore

-- SG § 55 Abs. 3 (Entlassung eines Soldaten auf Zeit auf seinen Antrag).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.SgS55

open NormVM.DeonticCore

/-- The three conditions of SG § 55 Abs. 3 as Boolean facts about one case. -/
structure Section55Facts where
  /-- Der Soldat auf Zeit ist auf seinen Antrag zu entlassen (Auslöser). -/
  antragGestellt : Bool
  /-- Das Verbleiben im Dienst bedeutet für ihn eine besondere Härte. -/
  besondereHaerte : Bool
  /-- Die Härte beruht auf persönlichen, insbesondere häuslichen, beruflichen oder wirtschaftlichen Gründen. -/
  persoenlicheGruende : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no application is made; Holds only when
    both the hardship and its grounds hold; otherwise Negated. -/
def section55Verdict (f : Section55Facts) : StatutoryVerdict :=
  if f.antragGestellt then
    (if f.besondereHaerte && f.persoenlicheGruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application: § 55 Abs. 3 is not engaged. -/
def factsSilent : Section55Facts :=
  { antragGestellt := false, besondereHaerte := true, persoenlicheGruende := true }

/-- Application with hardship but without personal grounds of the stated kind. -/
def factsNoGrounds : Section55Facts :=
  { antragGestellt := true, besondereHaerte := true, persoenlicheGruende := false }

/-- Application on personal grounds without a special hardship. -/
def factsNoHardship : Section55Facts :=
  { antragGestellt := true, besondereHaerte := false, persoenlicheGruende := true }

/-- Application, special hardship, personal grounds: all conditions hold. -/
def factsHolds : Section55Facts :=
  { antragGestellt := true, besondereHaerte := true, persoenlicheGruende := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section55Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the hardship condition fails. -/
theorem negated_witness : section55Verdict factsNoHardship = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all three conditions hold. -/
theorem holds_witness : section55Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: changing only the hardship condition flips Holds to Negated. -/
theorem boundary_witness :
    factsHolds.besondereHaerte = true ∧ factsNoHardship.besondereHaerte = false ∧
    factsHolds.antragGestellt = factsNoHardship.antragGestellt ∧
    factsHolds.persoenlicheGruende = factsNoHardship.persoenlicheGruende ∧
    section55Verdict factsHolds = StatutoryVerdict.holds ∧
    section55Verdict factsNoHardship = StatutoryVerdict.negated := by
  decide

/-- Holds forces every § 55 Abs. 3 condition. -/
theorem holds_requires_all_elements (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.holds) :
    f.antragGestellt = true ∧ f.besondereHaerte = true ∧
    f.persoenlicheGruende = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no application is made. -/
theorem silent_requires_no_application (f : Section55Facts)
    (h : section55Verdict f = StatutoryVerdict.silent) :
    f.antragGestellt = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.SgS55
