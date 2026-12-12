import NormVM.DeonticCore

-- PartG § 18 Abs. 4 Satz 2 (Anspruch bei fehlender Landesliste).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.PartgS18

open NormVM.DeonticCore

/-- The elements of PartG § 18 Abs. 4 Satz 2 und 3 as facts about one case. -/
structure Facts where
  /-- In einem Land war für die Partei keine Liste zugelassen (Auslöser) -/
  listeNichtZugelassen : Bool
  /-- Anteil der gültigen Stimmen im Wahl- oder Stimmkreis (Prozent x 100) -/
  stimmenanteilBps : Int
  /-- Partei einer nationalen Minderheit (Ausnahme) -/
  nationaleMinderheit : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.listeNichtZugelassen

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (f.nationaleMinderheit || decide (f.stimmenanteilBps ≥ 1000))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { listeNichtZugelassen := true, stimmenanteilBps := 1000, nationaleMinderheit := true }
def factsNegated : Facts := { listeNichtZugelassen := true, stimmenanteilBps := 0, nationaleMinderheit := false }
def factsSilent : Facts := { listeNichtZugelassen := false, stimmenanteilBps := 1000, nationaleMinderheit := false }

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

end NormVM.Clusters.PartgS18
