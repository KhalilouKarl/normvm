import NormVM.DeonticCore

-- BGB § 52 Abs. 2 (Sicherheitsleistung vor Auskehrung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS52

open NormVM.DeonticCore

/-- The elements of BGB § 52 Abs. 2 as facts about one case. -/
structure Facts where
  /-- Berichtigung einer Verbindlichkeit zur Zeit nicht ausführbar -/
  nichtAusfuehrbar : Bool
  /-- Verbindlichkeit ist streitig -/
  streitig : Bool
  /-- Dem Gläubiger ist Sicherheit geleistet -/
  sicherheitGeleistet : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := (f.nichtAusfuehrbar || f.streitig)

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := f.sicherheitGeleistet

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { nichtAusfuehrbar := true, streitig := true, sicherheitGeleistet := true }
def factsNegated : Facts := { nichtAusfuehrbar := true, streitig := true, sicherheitGeleistet := false }
def factsSilent : Facts := { nichtAusfuehrbar := false, streitig := false, sicherheitGeleistet := false }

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

end NormVM.Clusters.BgbS52
