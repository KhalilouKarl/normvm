import NormVM.DeonticCore

-- BGB § 31 (Haftung des Vereins für Organe).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS31

open NormVM.DeonticCore

/-- The elements of BGB § 31 as facts about one case. -/
structure Facts where
  /-- Vorstand, Vorstandsmitglied oder verfassungsmäßig berufener Vertreter handelt (Auslöser) -/
  organHandelt : Bool
  /-- In Ausführung der zustehenden Verrichtungen -/
  inAusfuehrung : Bool
  /-- Handlung verpflichtet zum Schadensersatz -/
  ersatzpflichtigeHandlung : Bool
  /-- Schaden wird einem Dritten zugefügt -/
  dritterGeschaedigt : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.organHandelt

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (f.inAusfuehrung && f.ersatzpflichtigeHandlung && f.dritterGeschaedigt)

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { organHandelt := true, inAusfuehrung := true, ersatzpflichtigeHandlung := true, dritterGeschaedigt := true }
def factsNegated : Facts := { organHandelt := true, inAusfuehrung := false, ersatzpflichtigeHandlung := true, dritterGeschaedigt := true }
def factsSilent : Facts := { organHandelt := false, inAusfuehrung := false, ersatzpflichtigeHandlung := false, dritterGeschaedigt := false }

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
    (f.organHandelt) = true ∧ ((((f.inAusfuehrung) = true) ∧ (f.ersatzpflichtigeHandlung) = true) ∧ (f.dritterGeschaedigt) = true) := by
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

end NormVM.Clusters.BgbS31
