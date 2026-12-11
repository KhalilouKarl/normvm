import NormVM.DeonticCore

-- BGB § 37 Abs. 1 (Berufung auf Verlangen einer Minderheit).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS37

open NormVM.DeonticCore

/-- The elements of BGB § 37 Abs. 1 as facts about one case. -/
structure Facts where
  /-- Mitglieder verlangen die Berufung (Auslöser) -/
  verlangenGestellt : Bool
  /-- Satzung bestimmt einen Teil der Mitglieder -/
  satzungTeilBestimmt : Bool
  /-- Durch die Satzung bestimmter Teil (nur relevant, wenn bestimmt) -/
  satzungTeilBps : Int
  /-- Anteil der Mitglieder, die das Verlangen stellen -/
  verlangendeBps : Int
  /-- Verlangen schriftlich gestellt -/
  schriftlich : Bool
  /-- Zweck und Gründe angegeben -/
  zweckGruende : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.verlangenGestellt

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (((f.satzungTeilBestimmt && decide (f.verlangendeBps ≥ f.satzungTeilBps)) || (!(f.satzungTeilBestimmt) && decide (f.verlangendeBps ≥ 1000))) && f.schriftlich && f.zweckGruende)

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { verlangenGestellt := true, satzungTeilBestimmt := true, satzungTeilBps := 1000, verlangendeBps := 1000, schriftlich := true, zweckGruende := true }
def factsNegated : Facts := { verlangenGestellt := true, satzungTeilBestimmt := true, satzungTeilBps := 1001, verlangendeBps := 1000, schriftlich := true, zweckGruende := true }
def factsSilent : Facts := { verlangenGestellt := false, satzungTeilBestimmt := false, satzungTeilBps := 1000, verlangendeBps := 1000, schriftlich := false, zweckGruende := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `satzung_teil_bps`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { verlangenGestellt := true, satzungTeilBestimmt := true, satzungTeilBps := 1001, verlangendeBps := 1000, schriftlich := true, zweckGruende := true }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.verlangenGestellt = factsHolds.verlangenGestellt ∧
    factsBoundary.satzungTeilBestimmt = factsHolds.satzungTeilBestimmt ∧
    factsBoundary.verlangendeBps = factsHolds.verlangendeBps ∧
    factsBoundary.schriftlich = factsHolds.schriftlich ∧
    factsBoundary.zweckGruende = factsHolds.zweckGruende := by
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
    (f.verlangenGestellt) = true ∧ ((((((f.satzungTeilBestimmt && decide (f.verlangendeBps ≥ f.satzungTeilBps)) || (!(f.satzungTeilBestimmt) && decide (f.verlangendeBps ≥ 1000)))) = true) ∧ (f.schriftlich) = true) ∧ (f.zweckGruende) = true) := by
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

end NormVM.Clusters.BgbS37
