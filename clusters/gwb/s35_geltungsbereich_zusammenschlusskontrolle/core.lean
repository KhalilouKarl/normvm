import NormVM.DeonticCore

-- GWB § 35 Abs. 1 (Umsatzschwellen der Zusammenschlusskontrolle).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GwbS35

open NormVM.DeonticCore

/-- The elements of GWB § 35 Abs. 1, Abs. 2, Abs. 3 as facts about one case. -/
structure Facts where
  /-- Ein Zusammenschluss steht an (Auslöser) -/
  zusammenschluss : Bool
  /-- Weltweiter Gesamtumsatz der beteiligten Unternehmen im letzten Geschäftsjahr, in Cent -/
  umsatzWeltweitCent : Int
  /-- Inlandsumsatz des einen beteiligten Unternehmens im letzten Geschäftsjahr, in Cent -/
  umsatzInlandEinesCent : Int
  /-- Inlandsumsatz eines anderen beteiligten Unternehmens im letzten Geschäftsjahr, in Cent -/
  umsatzInlandAnderesCent : Int
  /-- Zusammenschluss durch Zusammenlegung öffentlicher Einrichtungen und Betriebe im Zuge einer kommunalen Gebietsreform (Abs. 2 Satz 1) -/
  kommunaleGebietsreform : Bool
  /-- Ausnahme für kreditwirtschaftliche Verbundgruppen nach Abs. 2 Satz 2 und 3 -/
  verbundgruppeAusnahme : Bool
  /-- Europäische Kommission nach der Fusionskontrollverordnung ausschließlich zuständig (Abs. 3) -/
  euKommissionAusschliesslich : Bool
  deriving DecidableEq, Repr

/-- Trigger of the norm (if false the verdict is Silent). -/
def trig (f : Facts) : Bool := f.zusammenschluss

/-- Conditions that must all hold once the norm is triggered. -/
def cond (f : Facts) : Bool := (decide (f.umsatzWeltweitCent > 50000000000) && decide (f.umsatzInlandEinesCent > 5000000000) && decide (f.umsatzInlandAnderesCent > 1750000000) && !(f.kommunaleGebietsreform) && !(f.verbundgruppeAusnahme) && !(f.euKommissionAusschliesslich))

/-- Three-valued verdict: Silent when not triggered; Holds when the conditions are met; otherwise Negated. -/
def verdict (f : Facts) : StatutoryVerdict :=
  if trig f then
    (if cond f then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

def factsHolds : Facts := { zusammenschluss := true, umsatzWeltweitCent := 50000000001, umsatzInlandEinesCent := 50000000000, umsatzInlandAnderesCent := 5000000000, kommunaleGebietsreform := false, verbundgruppeAusnahme := false, euKommissionAusschliesslich := false }
def factsNegated : Facts := { zusammenschluss := true, umsatzWeltweitCent := 0, umsatzInlandEinesCent := 50000000000, umsatzInlandAnderesCent := 5000000000, kommunaleGebietsreform := false, verbundgruppeAusnahme := false, euKommissionAusschliesslich := false }
def factsSilent : Facts := { zusammenschluss := false, umsatzWeltweitCent := 50000000001, umsatzInlandEinesCent := 50000000000, umsatzInlandAnderesCent := 5000000000, kommunaleGebietsreform := false, verbundgruppeAusnahme := false, euKommissionAusschliesslich := false }

theorem holds_witness : verdict factsHolds = StatutoryVerdict.holds := by
  decide

theorem negated_witness : verdict factsNegated = StatutoryVerdict.negated := by
  decide

theorem silent_witness : verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary on `umsatz_weltweit_cent`: one unit away from the Holds witness, all other elements equal. -/
def factsBoundary : Facts := { zusammenschluss := true, umsatzWeltweitCent := 50000000000, umsatzInlandEinesCent := 50000000000, umsatzInlandAnderesCent := 5000000000, kommunaleGebietsreform := false, verbundgruppeAusnahme := false, euKommissionAusschliesslich := false }

theorem boundary_witness :
    verdict factsHolds = StatutoryVerdict.holds ∧
    verdict factsBoundary = StatutoryVerdict.negated ∧
    factsBoundary.zusammenschluss = factsHolds.zusammenschluss ∧
    factsBoundary.umsatzInlandEinesCent = factsHolds.umsatzInlandEinesCent ∧
    factsBoundary.umsatzInlandAnderesCent = factsHolds.umsatzInlandAnderesCent ∧
    factsBoundary.kommunaleGebietsreform = factsHolds.kommunaleGebietsreform ∧
    factsBoundary.verbundgruppeAusnahme = factsHolds.verbundgruppeAusnahme ∧
    factsBoundary.euKommissionAusschliesslich = factsHolds.euKommissionAusschliesslich := by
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
    (f.zusammenschluss) = true ∧ (((((((decide (f.umsatzWeltweitCent > 50000000000)) = true) ∧ (decide (f.umsatzInlandEinesCent > 5000000000)) = true) ∧ (decide (f.umsatzInlandAnderesCent > 1750000000)) = true) ∧ (!(f.kommunaleGebietsreform)) = true) ∧ (!(f.verbundgruppeAusnahme)) = true) ∧ (!(f.euKommissionAusschliesslich)) = true) := by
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

end NormVM.Clusters.GwbS35
