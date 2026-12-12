import NormVM.DeonticCore

-- StVG § 7 Abs. 1 bis 3 (Halterhaftung).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StvgS7

open NormVM.DeonticCore

/-- The elements of StVG § 7 Abs. 1 bis 3 as facts about one case. -/
structure Facts where
  /-- Schaden entsteht bei dem Betrieb eines Kraftfahrzeugs (Auslöser) -/
  betriebKfz : Bool
  /-- Ein Mensch wird getötet (Auslöser) -/
  menschGetoetet : Bool
  /-- Körper oder Gesundheit eines Menschen wird verletzt (Auslöser) -/
  koerperGesundheitVerletzt : Bool
  /-- Eine Sache wird beschädigt (Auslöser) -/
  sacheBeschaedigt : Bool
  /-- Die in Anspruch genommene Person ist der Halter (Auslöser) -/
  istHalter : Bool
  /-- Unfall wurde durch höhere Gewalt verursacht -/
  hoehereGewalt : Bool
  /-- Kfz wurde ohne Wissen und Willen des Halters benutzt; Benutzer weder vom Halter für den Betrieb angestellt noch das Kfz ihm überlassen (Abs. 3) -/
  schwarzfahrt : Bool
  /-- Benutzung durch Verschulden des Halters ermöglicht (Abs. 3 Satz 1) -/
  ermoeglichtDurchVerschulden : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := (f.betriebKfz && (f.menschGetoetet || f.koerperGesundheitVerletzt || f.sacheBeschaedigt) && f.istHalter)

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (!(f.hoehereGewalt) && (!(f.schwarzfahrt) || f.ermoeglichtDurchVerschulden))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { betriebKfz := true, menschGetoetet := true, koerperGesundheitVerletzt := true, sacheBeschaedigt := true, istHalter := true, hoehereGewalt := false, schwarzfahrt := true, ermoeglichtDurchVerschulden := true }
def factsNegated : Facts := { betriebKfz := true, menschGetoetet := true, koerperGesundheitVerletzt := true, sacheBeschaedigt := true, istHalter := true, hoehereGewalt := true, schwarzfahrt := true, ermoeglichtDurchVerschulden := true }
def factsSilent : Facts := { betriebKfz := false, menschGetoetet := false, koerperGesundheitVerletzt := false, sacheBeschaedigt := false, istHalter := false, hoehereGewalt := false, schwarzfahrt := false, ermoeglichtDurchVerschulden := false }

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
    ((f.betriebKfz && (f.menschGetoetet || f.koerperGesundheitVerletzt || f.sacheBeschaedigt) && f.istHalter)) = true ∧ (((!(f.hoehereGewalt)) = true) ∧ ((!(f.schwarzfahrt) || f.ermoeglichtDurchVerschulden)) = true) := by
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

end NormVM.Clusters.StvgS7
