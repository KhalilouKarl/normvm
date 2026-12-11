import NormVM.DeonticCore

-- ArbZG § 3 Satz 2 (Verlängerung der Arbeitszeit auf bis zu zehn Stunden).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ArbzgS3

open NormVM.DeonticCore

/-- The elements of ArbZG § 3 Satz 2 as facts about one case. -/
structure Facts where
  /-- Werktägliche Arbeitszeit in Hundertstelstunden (Auslöser) -/
  arbeitszeitHundertstel : Int
  /-- Im Durchschnitt acht Stunden werktäglich innerhalb von sechs Kalendermonaten nicht überschritten -/
  ausgleichSechsMonate : Bool
  /-- Im Durchschnitt acht Stunden werktäglich innerhalb von 24 Wochen nicht überschritten -/
  ausgleich24Wochen : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := decide (f.arbeitszeitHundertstel > 800)

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (decide (f.arbeitszeitHundertstel ≤ 1000) && (f.ausgleichSechsMonate || f.ausgleich24Wochen))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { arbeitszeitHundertstel := 1000, ausgleichSechsMonate := true, ausgleich24Wochen := true }
def factsNegated : Facts := { arbeitszeitHundertstel := 1001, ausgleichSechsMonate := true, ausgleich24Wochen := true }
def factsSilent : Facts := { arbeitszeitHundertstel := 0, ausgleichSechsMonate := true, ausgleich24Wochen := true }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `arbeitszeit_hundertstel`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { arbeitszeitHundertstel := 1001, ausgleichSechsMonate := true, ausgleich24Wochen := true }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.ausgleichSechsMonate = factsHolds.ausgleichSechsMonate ∧
    factsBoundary.ausgleich24Wochen = factsHolds.ausgleich24Wochen := by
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
    (decide (f.arbeitszeitHundertstel > 800)) = true ∧ (((decide (f.arbeitszeitHundertstel ≤ 1000)) = true) ∧ ((f.ausgleichSechsMonate || f.ausgleich24Wochen)) = true) := by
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

end NormVM.Clusters.ArbzgS3
