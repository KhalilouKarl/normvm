import NormVM.DeonticCore

-- BGB § 9 Abs. 1 Satz 2 und Abs. 2. BGB § 9 Abs. 1 Satz 2 (Wohnsitz eines Soldaten ohne inländischen Standort).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS9

open NormVM.DeonticCore

/-- The elements of BGB § 9 Abs. 1 Satz 2 und Abs. 2 as facts about one case. -/
structure Facts where
  /-- Soldat hat im Inland keinen Standort (Auslöser) -/
  keinInlandsstandort : Bool
  /-- Wehrdienst nur auf Grund der Wehrpflicht -/
  nurWehrpflicht : Bool
  /-- Kann nicht selbständig einen Wohnsitz begründen -/
  nichtWohnsitzfaehig : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.keinInlandsstandort

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := !((f.nurWehrpflicht || f.nichtWohnsitzfaehig))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { keinInlandsstandort := true, nurWehrpflicht := false, nichtWohnsitzfaehig := false }
def factsNegated : Facts := { keinInlandsstandort := true, nurWehrpflicht := true, nichtWohnsitzfaehig := false }
def factsSilent : Facts := { keinInlandsstandort := false, nurWehrpflicht := false, nichtWohnsitzfaehig := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Holds forces the trigger and every condition. -/
theorem holds_requires_all_elements (f : Facts) (h : verdict f = StatutoryVerdict.holds) :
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

end NormVM.Clusters.BgbS9
