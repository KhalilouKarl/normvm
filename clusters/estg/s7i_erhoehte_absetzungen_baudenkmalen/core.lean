import NormVM.DeonticCore

-- EStG § 7i Abs. 1 Satz 1, 3, 7 (erhöhte Absetzungen bei Baudenkmalen): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS7i

open NormVM.DeonticCore

/-- Conditions of EStG § 7i Abs. 1 as Boolean facts about one building or building part. -/
structure S7iFacts where
  /-- Trigger: im Inland belegenes Gebäude oder Gebäudeteil ist nach Landesrecht ein Baudenkmal. -/
  baudenkmalInGermany : Bool
  /-- Satz 1: Baumaßnahmen sind zur Erhaltung als Baudenkmal oder zur sinnvollen Nutzung erforderlich. -/
  worksForPreservationOrUsefulUse : Bool
  /-- Satz 7: Herstellungs- oder Anschaffungskosten sind nicht durch öffentliche Zuschüsse gedeckt. -/
  costsNotCoveredByPublicSubsidies : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the building is not a Baudenkmal;
    Holds only when every condition holds; otherwise Negated. -/
def s7iVerdict (f : S7iFacts) : StatutoryVerdict :=
  if f.baudenkmalInGermany then
    (if f.worksForPreservationOrUsefulUse && f.costsNotCoveredByPublicSubsidies
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Baudenkmal: § 7i is not engaged. -/
def factsSilent : S7iFacts :=
  { baudenkmalInGermany := false, worksForPreservationOrUsefulUse := false,
    costsNotCoveredByPublicSubsidies := false }

/-- Baudenkmal with all conditions met. -/
def factsHolds : S7iFacts :=
  { baudenkmalInGermany := true, worksForPreservationOrUsefulUse := true,
    costsNotCoveredByPublicSubsidies := true }

/-- Same as factsHolds, but the works are neither for preservation nor for useful use. -/
def factsWorksFail : S7iFacts :=
  { baudenkmalInGermany := true, worksForPreservationOrUsefulUse := false,
    costsNotCoveredByPublicSubsidies := true }

/-- Baudenkmal with two conditions failing. -/
def factsMultiFail : S7iFacts :=
  { baudenkmalInGermany := true, worksForPreservationOrUsefulUse := false,
    costsNotCoveredByPublicSubsidies := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : s7iVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : s7iVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : s7iVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the works condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    s7iVerdict factsHolds = StatutoryVerdict.holds ∧
    s7iVerdict factsWorksFail = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of § 7i Abs. 1. -/
theorem holds_requires_all_elements (f : S7iFacts)
    (h : s7iVerdict f = StatutoryVerdict.holds) :
    f.baudenkmalInGermany = true ∧ f.worksForPreservationOrUsefulUse = true ∧
    f.costsNotCoveredByPublicSubsidies = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the building is not a Baudenkmal. -/
theorem silent_requires_trigger (f : S7iFacts)
    (h : s7iVerdict f = StatutoryVerdict.silent) :
    f.baudenkmalInGermany = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS7i
