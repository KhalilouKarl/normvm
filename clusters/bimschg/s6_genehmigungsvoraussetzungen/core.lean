import NormVM.DeonticCore

-- BImSchG § 6 Abs. 3 (Änderungsgenehmigung trotz nicht eingehaltener Immissionswerte).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BimschgS6

open NormVM.DeonticCore

/-- The trigger and the four alternatives Nr. 1 to 4 of § 6 Abs. 3 as Boolean facts. -/
structure Bimschg6Facts where
  /-- E0: Trigger, nach Durchführung nicht alle Immissionswerte eingehalten. -/
  immissionswerteNichtEingehalten : Bool
  /-- E1: Nr. 1, Immissionsbeitrag deutlich und über nachträgliche Anordnungen hinaus reduziert. -/
  immissionsbeitragReduziert : Bool
  /-- E2: Nr. 2, weitere Maßnahmen zur Luftreinhaltung werden durchgeführt. -/
  weitereLuftreinhaltung : Bool
  /-- E3: Nr. 3, Immissionsmanagementplan wird vorgelegt. -/
  immissionsmanagementplan : Bool
  /-- E4: Nr. 4, die konkreten Umstände erfordern keinen Widerruf. -/
  keineWiderrufsgruende : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger is absent; Holds only when all
    four conditions hold; otherwise Negated. -/
def bimschg6Verdict (f : Bimschg6Facts) : StatutoryVerdict :=
  if f.immissionswerteNichtEingehalten then
    (if f.immissionsbeitragReduziert && f.weitereLuftreinhaltung
        && f.immissionsmanagementplan && f.keineWiderrufsgruende
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger absent: § 6 Abs. 3 is not engaged. -/
def factsSilent : Bimschg6Facts :=
  { immissionswerteNichtEingehalten := false, immissionsbeitragReduziert := false,
    weitereLuftreinhaltung := false, immissionsmanagementplan := false,
    keineWiderrufsgruende := false }

/-- Trigger present, Nr. 3 Immissionsmanagementplan missing (4 of 5 elements). -/
def factsNoPlan : Bimschg6Facts :=
  { immissionswerteNichtEingehalten := true, immissionsbeitragReduziert := true,
    weitereLuftreinhaltung := true, immissionsmanagementplan := false,
    keineWiderrufsgruende := true }

/-- Trigger present and all four conditions hold (5 of 5 elements). -/
def factsAll : Bimschg6Facts :=
  { immissionswerteNichtEingehalten := true, immissionsbeitragReduziert := true,
    weitereLuftreinhaltung := true, immissionsmanagementplan := true,
    keineWiderrufsgruende := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : bimschg6Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: one missing condition blocks the consequence. -/
theorem negated_witness : bimschg6Verdict factsNoPlan = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: trigger and all four conditions. -/
theorem holds_witness : bimschg6Verdict factsAll = StatutoryVerdict.holds := by
  decide

/-- Boundary: the two inputs differ only in Nr. 3, and the verdict flips
    from Holds to Negated. -/
theorem boundary_witness :
    bimschg6Verdict factsAll = StatutoryVerdict.holds ∧
    bimschg6Verdict factsNoPlan = StatutoryVerdict.negated ∧
    factsAll.immissionsmanagementplan = true ∧
    factsNoPlan.immissionsmanagementplan = false := by
  decide

/-- Holds forces the trigger and every condition Nr. 1 to 4. -/
theorem holds_requires_all_elements (f : Bimschg6Facts)
    (h : bimschg6Verdict f = StatutoryVerdict.holds) :
    f.immissionswerteNichtEingehalten = true ∧ f.immissionsbeitragReduziert = true ∧
    f.weitereLuftreinhaltung = true ∧ f.immissionsmanagementplan = true ∧
    f.keineWiderrufsgruende = true := by
  cases f with
  | mk t b w m k =>
    cases t <;> cases b <;> cases w <;> cases m <;> cases k <;> revert h <;> decide

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Bimschg6Facts)
    (h : bimschg6Verdict f = StatutoryVerdict.silent) :
    f.immissionswerteNichtEingehalten = false := by
  cases f with
  | mk t b w m k =>
    cases t <;> cases b <;> cases w <;> cases m <;> cases k <;> revert h <;> decide

end NormVM.Clusters.BimschgS6
