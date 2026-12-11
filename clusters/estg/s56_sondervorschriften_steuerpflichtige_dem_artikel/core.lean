import NormVM.DeonticCore

-- EStG § 56 (Sondervorschriften für Steuerpflichtige im Gebiet des Artikels 3 des Einigungsvertrages):
-- formal conditions for the application of § 7 Abs. 5 EStG to buildings.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS56

open NormVM.DeonticCore

/-- Conditions of EStG § 56 as facts about one building and one taxpayer.
    The acquisition date is an integer in YYYYMMDD form. -/
structure Section56Facts where
  /-- Trigger: Wohnsitz oder gewöhnlicher Aufenthalt im Gebiet am 31. Dezember 1990 und kein
      Wohnsitz oder gewöhnlicher Aufenthalt im bisherigen Geltungsbereich im Jahr 1990. -/
  taxpayerEast1990 : Bool
  /-- Gebäude, die in dem Gebiet angeschafft oder hergestellt worden sind. -/
  buildingInEastArea : Bool
  /-- Datum der Anschaffung oder Herstellung (YYYYMMDD). -/
  acquisitionDate : Int
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the trigger fails; Holds when the building condition
    holds and the acquisition date lies after 31 December 1990; otherwise Negated. -/
def section56Verdict (f : Section56Facts) : StatutoryVerdict :=
  if f.taxpayerEast1990 then
    (if f.buildingInEastArea && decide (19901231 < f.acquisitionDate)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Trigger fails: § 56 is not engaged. -/
def factsSilent : Section56Facts :=
  { taxpayerEast1990 := false, buildingInEastArea := true, acquisitionDate := 19910101 }

/-- Trigger holds, building in the area, acquired on 1 January 1991 (first day after 31 Dec 1990). -/
def factsHolds : Section56Facts :=
  { taxpayerEast1990 := true, buildingInEastArea := true, acquisitionDate := 19910101 }

/-- Same as factsHolds, but the acquisition date is 31 December 1990 (not after that date). -/
def factsNotAfter : Section56Facts :=
  { taxpayerEast1990 := true, buildingInEastArea := true, acquisitionDate := 19901231 }

/-- Trigger holds, but the building is not in the area (several conditions failing). -/
def factsNotInArea : Section56Facts :=
  { taxpayerEast1990 := true, buildingInEastArea := false, acquisitionDate := 19950101 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section56Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section56Verdict factsNotInArea = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section56Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: the acquisition date moves from 1 January 1991 to 31 December 1990, with all
    other facts fixed; the verdict changes from Holds to Negated. -/
theorem boundary_witness :
    section56Verdict factsHolds = StatutoryVerdict.holds ∧
    section56Verdict factsNotAfter = StatutoryVerdict.negated := by
  decide

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_trigger (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.silent) :
    f.taxpayerEast1990 = false := by
  unfold section56Verdict at h
  split at h
  · split at h <;> cases h
  · rename_i hf
    cases hA : f.taxpayerEast1990
    · rfl
    · exact absurd hA hf

/-- Holds forces the trigger, the building condition and the date after 31 December 1990. -/
theorem holds_requires_all_elements (f : Section56Facts)
    (h : section56Verdict f = StatutoryVerdict.holds) :
    f.taxpayerEast1990 = true ∧ f.buildingInEastArea = true ∧
    19901231 < f.acquisitionDate := by
  unfold section56Verdict at h
  split at h
  · rename_i ht
    split at h
    · rename_i hc
      rw [Bool.and_eq_true] at hc
      exact ⟨ht, hc.1, of_decide_eq_true hc.2⟩
    · cases h
  · cases h

end NormVM.Clusters.EstgS56
