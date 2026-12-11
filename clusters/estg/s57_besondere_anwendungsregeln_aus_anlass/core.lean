import NormVM.DeonticCore

-- EStG § 57 Abs. 1 (Anwendung bestimmter Vorschriften auf Tatbestände im Gebiet nach
-- Artikel 3 des Einigungsvertrages nach dem 31. Dezember 1990): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS57

open NormVM.DeonticCore

/-- Conditions of EStG § 57 Abs. 1 as facts about one Tatbestand. -/
structure Section57Facts where
  /-- Trigger: die betroffene Vorschrift ist eine der in Abs. 1 genannten. -/
  concernsListedProvision : Bool
  /-- Der Tatbestand ist im in Artikel 3 des Einigungsvertrages genannten Gebiet verwirklicht worden. -/
  realizedInGebiet : Bool
  /-- Datum der Verwirklichung als YYYYMMDD. -/
  realizedDate : Int
  deriving DecidableEq, Repr

/-- Silent when the provision is not one of those listed in Abs. 1; Holds only when the
    Tatbestand was realized in the area and after 31 December 1990 (date 19901231 excluded);
    otherwise Negated. -/
def section57Verdict (f : Section57Facts) : StatutoryVerdict :=
  if f.concernsListedProvision then
    (if f.realizedInGebiet && decide (f.realizedDate > 19901231)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Provision not listed in Abs. 1: § 57 Abs. 1 is not engaged. -/
def factsSilent : Section57Facts :=
  { concernsListedProvision := false, realizedInGebiet := false, realizedDate := 20260101 }

/-- Listed provision, realized in the area, realized after 31 December 1990. -/
def factsHolds : Section57Facts :=
  { concernsListedProvision := true, realizedInGebiet := true, realizedDate := 19950615 }

/-- Listed provision, realized outside the area and before 1991. -/
def factsMultiFail : Section57Facts :=
  { concernsListedProvision := true, realizedInGebiet := false, realizedDate := 19850101 }

/-- Boundary, low side: realized on 31 December 1990 (not after that date). -/
def factsBoundaryLow : Section57Facts :=
  { concernsListedProvision := true, realizedInGebiet := true, realizedDate := 19901231 }

/-- Boundary, high side: realized on 1 January 1991. -/
def factsBoundaryHigh : Section57Facts :=
  { concernsListedProvision := true, realizedInGebiet := true, realizedDate := 19910101 }

/-- Non-empty Silent witness. -/
theorem silent_witness : section57Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section57Verdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section57Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: moving the realization date from 31 December 1990 to 1 January 1991 turns
    Negated into Holds. Only realizedDate differs. -/
theorem boundary_witness :
    section57Verdict factsBoundaryLow = StatutoryVerdict.negated ∧
    section57Verdict factsBoundaryHigh = StatutoryVerdict.holds := by
  decide

/-- Holds forces the trigger, the territorial condition and a date after 31 December 1990. -/
theorem holds_requires_all_elements (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.holds) :
    f.concernsListedProvision = true ∧ f.realizedInGebiet = true ∧
    f.realizedDate > 19901231 := by
  unfold section57Verdict at h
  split at h
  · rename_i hl
    split at h
    · rename_i hc
      obtain ⟨hg, hd⟩ := (Bool.and_eq_true _ _).mp hc
      exact ⟨hl, hg, of_decide_eq_true hd⟩
    · cases h
  · cases h

/-- Silent is reached only when the provision is not one of those listed in Abs. 1. -/
theorem silent_requires_unlisted (f : Section57Facts)
    (h : section57Verdict f = StatutoryVerdict.silent) :
    f.concernsListedProvision = false := by
  unfold section57Verdict at h
  split at h
  · split at h
    · cases h
    · cases h
  · rename_i hl
    cases hx : f.concernsListedProvision
    · rfl
    · exact absurd hx hl

end NormVM.Clusters.EstgS57
