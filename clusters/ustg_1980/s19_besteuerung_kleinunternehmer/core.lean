import NormVM.DeonticCore

-- UStG § 19 Abs. 1 Satz 1 (Steuerbefreiung der Kleinunternehmer).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Ustg1980S19

open NormVM.DeonticCore

/-- The elements of UStG § 19 Abs. 1 Satz 1, Abs. 3 Satz 1, Abs. 6 Satz 1 as facts about one case. -/
structure Facts where
  /-- Unternehmer ist im Inland oder in den in § 1 Absatz 3 bezeichneten Gebieten ansässig (Auslöser) -/
  ansaessig : Bool
  /-- Gesamtumsatz im vorangegangenen Kalenderjahr (Cent) -/
  vorjahrCents : Int
  /-- Gesamtumsatz im laufenden Kalenderjahr (Cent) -/
  laufendCents : Int
  /-- Innergemeinschaftliche Lieferung neuer Fahrzeuge (Ausnahme) -/
  neueFahrzeuge : Bool
  /-- Wirksamer, für den Besteuerungszeitraum bindender Verzicht auf die Anwendung des Absatzes 1 (Abs. 3) -/
  verzichtAbs3 : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.ansaessig

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (decide (f.vorjahrCents ≤ 2500000) && decide (f.laufendCents ≤ 10000000) && !(f.neueFahrzeuge) && !(f.verzichtAbs3))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { ansaessig := true, vorjahrCents := 2500000, laufendCents := 2500000, neueFahrzeuge := false, verzichtAbs3 := false }
def factsNegated : Facts := { ansaessig := true, vorjahrCents := 2500001, laufendCents := 2500000, neueFahrzeuge := false, verzichtAbs3 := false }
def factsSilent : Facts := { ansaessig := false, vorjahrCents := 2500000, laufendCents := 2500000, neueFahrzeuge := false, verzichtAbs3 := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `vorjahr_cents`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { ansaessig := true, vorjahrCents := 2500001, laufendCents := 2500000, neueFahrzeuge := false, verzichtAbs3 := false }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.ansaessig = factsHolds.ansaessig ∧
    factsBoundary.laufendCents = factsHolds.laufendCents ∧
    factsBoundary.neueFahrzeuge = factsHolds.neueFahrzeuge ∧
    factsBoundary.verzichtAbs3 = factsHolds.verzichtAbs3 := by
  decide

/-- Holds forces the trigger and the conjunction of conditions. -/
theorem holds_requires_trigger_and_conditions (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
    trig f = true ∧ cond f = true := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · rename_i h2
      exact ⟨h1, h2⟩
    · cases h
  · cases h

/-- Holds forces the trigger and each listed condition separately. -/
theorem holds_requires_each_condition (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
    (f.ansaessig) = true ∧ (((((decide (f.vorjahrCents ≤ 2500000)) = true) ∧ (decide (f.laufendCents ≤ 10000000)) = true) ∧ (!(f.neueFahrzeuge)) = true) ∧ (!(f.verzichtAbs3)) = true) := by
  have h12 := holds_requires_trigger_and_conditions f h
  have h1 := h12.1
  have h2 := h12.2
  unfold trig at h1
  unfold cond at h2
  repeat rw [Bool.and_eq_true] at h2
  exact ⟨h1, h2⟩

/-- Negated means triggered with at least one condition failing. -/
theorem negated_means_condition_fails (f : Facts) (h : verdict f = StatutoryVerdict.negated) :
    trig f = true ∧ cond f = false := by
  unfold verdict at h
  split at h
  · rename_i h1
    split at h
    · cases h
    · rename_i h2
      exact ⟨h1, Bool.eq_false_iff.mpr h2⟩
  · cases h

/-- Silent is reached only when the trigger is absent. -/
theorem silent_requires_no_trigger (f : Facts) (h : verdict f = StatutoryVerdict.silent) :
    trig f = false := by
  unfold verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i h1
    exact Bool.eq_false_iff.mpr h1

end NormVM.Clusters.Ustg1980S19
