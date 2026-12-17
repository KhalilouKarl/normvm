import NormVM.DeonticCore

-- EntgFG § 3 Abs. 1 Satz 1 (Anspruch auf Entgeltfortzahlung im Krankheitsfall).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EntgfgS3

open NormVM.DeonticCore

/-- The elements of EntgFG § 3 Abs. 1 Satz 1 und 2, Abs. 3 as facts about one case. -/
structure Facts where
  /-- Arbeitnehmer durch Arbeitsunfähigkeit infolge Krankheit an der Arbeitsleistung verhindert (Auslöser) -/
  verhindertKrankheit : Bool
  /-- Den Arbeitnehmer trifft ein Verschulden -/
  verschulden : Bool
  /-- Ununterbrochene Dauer des Arbeitsverhältnisses in Tagen -/
  dauerTage : Int
  /-- Erneute Arbeitsunfähigkeit infolge derselben Krankheit, für die bereits sechs Wochen Entgeltfortzahlung geleistet wurden -/
  fortsetzungserkrankungAusgeschoepft : Bool
  /-- Vor der erneuten Arbeitsunfähigkeit mindestens sechs Monate nicht infolge derselben Krankheit arbeitsunfähig (Satz 2 Nr. 1) -/
  sechsMonateFrei : Bool
  /-- Seit Beginn der ersten Arbeitsunfähigkeit infolge derselben Krankheit zwölf Monate abgelaufen (Satz 2 Nr. 2) -/
  zwoelfMonateAbgelaufen : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.verhindertKrankheit

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (!(f.verschulden) && decide (f.dauerTage ≥ 28) && (!(f.fortsetzungserkrankungAusgeschoepft) || f.sechsMonateFrei || f.zwoelfMonateAbgelaufen))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { verhindertKrankheit := true, verschulden := false, dauerTage := 28, fortsetzungserkrankungAusgeschoepft := true, sechsMonateFrei := true, zwoelfMonateAbgelaufen := true }
def factsNegated : Facts := { verhindertKrankheit := true, verschulden := true, dauerTage := 28, fortsetzungserkrankungAusgeschoepft := true, sechsMonateFrei := true, zwoelfMonateAbgelaufen := true }
def factsSilent : Facts := { verhindertKrankheit := false, verschulden := false, dauerTage := 28, fortsetzungserkrankungAusgeschoepft := false, sechsMonateFrei := false, zwoelfMonateAbgelaufen := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `dauer_tage`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { verhindertKrankheit := true, verschulden := false, dauerTage := 27, fortsetzungserkrankungAusgeschoepft := true, sechsMonateFrei := true, zwoelfMonateAbgelaufen := true }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.verhindertKrankheit = factsHolds.verhindertKrankheit ∧
    factsBoundary.verschulden = factsHolds.verschulden ∧
    factsBoundary.fortsetzungserkrankungAusgeschoepft = factsHolds.fortsetzungserkrankungAusgeschoepft ∧
    factsBoundary.sechsMonateFrei = factsHolds.sechsMonateFrei ∧
    factsBoundary.zwoelfMonateAbgelaufen = factsHolds.zwoelfMonateAbgelaufen := by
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
    (f.verhindertKrankheit) = true ∧ ((((!(f.verschulden)) = true) ∧ (decide (f.dauerTage ≥ 28)) = true) ∧ ((!(f.fortsetzungserkrankungAusgeschoepft) || f.sechsMonateFrei || f.zwoelfMonateAbgelaufen)) = true) := by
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

end NormVM.Clusters.EntgfgS3
