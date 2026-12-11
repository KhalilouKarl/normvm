import NormVM.DeonticCore

-- SGB VI § 235 Abs. 1 Satz 1 (Anspruch auf Regelaltersrente).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.Sgb6S235

open NormVM.DeonticCore

/-- The elements of SGB VI § 235 Abs. 1 Satz 1 as facts about one case. -/
structure Facts where
  /-- Versicherte, vor dem 1. Januar 1964 geboren (Auslöser) -/
  geborenVor1964 : Bool
  /-- Regelaltersgrenze erreicht -/
  regelaltersgrenzeErreicht : Bool
  /-- Allgemeine Wartezeit erfüllt -/
  wartezeitErfuellt : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.geborenVor1964

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (f.regelaltersgrenzeErreicht && f.wartezeitErfuellt)

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { geborenVor1964 := true, regelaltersgrenzeErreicht := true, wartezeitErfuellt := true }
def factsNegated : Facts := { geborenVor1964 := true, regelaltersgrenzeErreicht := false, wartezeitErfuellt := true }
def factsSilent : Facts := { geborenVor1964 := false, regelaltersgrenzeErreicht := false, wartezeitErfuellt := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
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
    (f.geborenVor1964) = true ∧ (((f.regelaltersgrenzeErreicht) = true) ∧ (f.wartezeitErfuellt) = true) := by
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

end NormVM.Clusters.Sgb6S235
