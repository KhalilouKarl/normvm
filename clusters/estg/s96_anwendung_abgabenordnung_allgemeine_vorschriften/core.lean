import NormVM.DeonticCore

-- EStG § 96 Abs. 2 Satz 1 (Haftung des Anbieters): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS96

open NormVM.DeonticCore

/-- Conditions of EStG § 96 Abs. 2 Satz 1 as Boolean facts about one case. -/
structure Section96Facts where
  /-- Trigger: der Anbieter hat unrichtige oder unvollständige Daten übermittelt
      oder Daten pflichtwidrig nicht übermittelt. -/
  providerDataFailure : Bool
  /-- Der Anbieter handelt vorsätzlich oder grob fahrlässig. -/
  providerCulpable : Bool
  /-- Der Zulageberechtigte ist seiner Informationspflicht zutreffend und rechtzeitig nachgekommen. -/
  holderInfoDutyMet : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the provider's data failure is absent;
    Holds only when the provider acted culpably and the holder met the information duty;
    otherwise Negated. -/
def section96Verdict (f : Section96Facts) : StatutoryVerdict :=
  if f.providerDataFailure then
    (if f.providerCulpable && f.holderInfoDutyMet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No data failure of the provider: § 96 Abs. 2 Satz 1 is not engaged. -/
def factsSilent : Section96Facts :=
  { providerDataFailure := false, providerCulpable := false, holderInfoDutyMet := false }

/-- Data failure, culpable, and the holder met the information duty. -/
def factsHolds : Section96Facts :=
  { providerDataFailure := true, providerCulpable := true, holderInfoDutyMet := true }

/-- Same as factsHolds, but the provider was not culpable. -/
def factsNotCulpable : Section96Facts :=
  { providerDataFailure := true, providerCulpable := false, holderInfoDutyMet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section96Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section96Verdict factsNotCulpable = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section96Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the culpability element from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section96Verdict factsHolds = StatutoryVerdict.holds ∧
    section96Verdict factsNotCulpable = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Satz 1. -/
theorem holds_requires_all_elements (f : Section96Facts)
    (h : section96Verdict f = StatutoryVerdict.holds) :
    f.providerDataFailure = true ∧ f.providerCulpable = true ∧
    f.holderInfoDutyMet = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the provider's data failure is absent. -/
theorem silent_requires_no_trigger (f : Section96Facts)
    (h : section96Verdict f = StatutoryVerdict.silent) :
    f.providerDataFailure = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS96
