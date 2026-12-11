import NormVM.DeonticCore

-- EStG § 58 Abs. 1 (weitere Anwendung der Sonderabschreibungsvorschriften für Wirtschaftsgüter,
-- angeschafft oder hergestellt zwischen 31. Dezember 1989 und 1. Januar 1991 im Gebiet nach Art. 3 EinigVtr).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS58

open NormVM.DeonticCore

/-- Conditions of EStG § 58 Abs. 1 as facts about one asset. The date is YYYYMMDD. -/
structure Section58Facts where
  /-- Trigger: das Wirtschaftsgut ist im Gebiet nach Art. 3 EinigVtr angeschafft oder hergestellt worden. -/
  inTerritoryAcquired : Bool
  /-- Datum der Anschaffung oder Herstellung (YYYYMMDD). -/
  acquisitionDate : Int
  deriving DecidableEq, Repr

/-- Window of Abs. 1: nach dem 31. Dezember 1989 und vor dem 1. Januar 1991. -/
def inWindow (d : Int) : Bool :=
  decide (19891231 < d) && decide (d < 19910101)

/-- Three-valued verdict. Silent when the asset was not acquired or manufactured in the territory;
    Holds when the acquisition date lies in the window; otherwise Negated. -/
def section58Verdict (f : Section58Facts) : StatutoryVerdict :=
  if f.inTerritoryAcquired then
    (if inWindow f.acquisitionDate then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Holds case: acquired in the territory on 15 June 1990. -/
def factsHolds : Section58Facts :=
  { inTerritoryAcquired := true, acquisitionDate := 19900615 }

/-- Negated case: acquired in the territory on 31 December 1989, one day before the window. -/
def factsBeforeWindow : Section58Facts :=
  { inTerritoryAcquired := true, acquisitionDate := 19891231 }

/-- Silent case: not acquired or manufactured in the territory. -/
def factsSilent : Section58Facts :=
  { inTerritoryAcquired := false, acquisitionDate := 19900615 }

/-- Non-empty Holds witness. -/
theorem holds_witness : section58Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section58Verdict factsBeforeWindow = StatutoryVerdict.negated := by
  decide

/-- Non-empty Silent witness. -/
theorem silent_witness : section58Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Boundary at the lower edge: 31 December 1989 (outside the window) gives Negated,
    1 January 1990 (first day inside the window) gives Holds. Only the date differs. -/
theorem boundary_witness :
    section58Verdict { inTerritoryAcquired := true, acquisitionDate := 19891231 } = StatutoryVerdict.negated ∧
    section58Verdict { inTerritoryAcquired := true, acquisitionDate := 19900101 } = StatutoryVerdict.holds := by
  decide

/-- Holds requires the trigger. -/
theorem holds_requires_trigger (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.holds) : f.inTerritoryAcquired = true := by
  unfold section58Verdict at h
  split at h
  · assumption
  · cases h

/-- Holds requires the acquisition date to lie in the window. -/
theorem holds_requires_window (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.holds) : inWindow f.acquisitionDate = true := by
  unfold section58Verdict at h
  split at h
  · split at h
    · assumption
    · cases h
  · cases h

/-- Silent is reached only when the trigger fails. -/
theorem silent_requires_no_trigger (f : Section58Facts)
    (h : section58Verdict f = StatutoryVerdict.silent) : ¬ (f.inTerritoryAcquired = true) := by
  intro ht
  unfold section58Verdict at h
  split at h
  · split at h <;> cases h
  · contradiction

end NormVM.Clusters.EstgS58
