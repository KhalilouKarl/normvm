import NormVM.DeonticCore

-- BGB § 312g Abs. 1 (Widerrufsrecht des Verbrauchers).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BgbS312g

open NormVM.DeonticCore

/-- The elements of BGB § 312g Abs. 1, Abs. 2 Satz 1, Abs. 3 as facts about one case. -/
structure Facts where
  /-- Die Vertragspartei ist Verbraucher (Auslöser) -/
  verbraucher : Bool
  /-- Außerhalb von Geschäftsräumen geschlossener Vertrag -/
  ausserhalbGeschaeftsraeumen : Bool
  /-- Fernabsatzvertrag -/
  fernabsatz : Bool
  /-- Vertrag fällt unter Abs. 2 Nr. 1 bis 13 und die Parteien haben nichts anderes vereinbart -/
  ausschlussAbs2 : Bool
  /-- Dem Verbraucher steht bereits ein vorrangiges Widerrufsrecht nach Abs. 3 zu -/
  ausschlussAbs3 : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.verbraucher

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := ((f.ausserhalbGeschaeftsraeumen || f.fernabsatz) && !(f.ausschlussAbs2) && !(f.ausschlussAbs3))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { verbraucher := true, ausserhalbGeschaeftsraeumen := true, fernabsatz := true, ausschlussAbs2 := false, ausschlussAbs3 := false }
def factsNegated : Facts := { verbraucher := true, ausserhalbGeschaeftsraeumen := true, fernabsatz := true, ausschlussAbs2 := true, ausschlussAbs3 := false }
def factsSilent : Facts := { verbraucher := false, ausserhalbGeschaeftsraeumen := false, fernabsatz := false, ausschlussAbs2 := false, ausschlussAbs3 := false }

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
    (f.verbraucher) = true ∧ (((((f.ausserhalbGeschaeftsraeumen || f.fernabsatz)) = true) ∧ (!(f.ausschlussAbs2)) = true) ∧ (!(f.ausschlussAbs3)) = true) := by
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

end NormVM.Clusters.BgbS312g
