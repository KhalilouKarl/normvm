import NormVM.DeonticCore

-- UrhG § 97 Abs. 1 Satz 1 und 2 (Unterlassungsanspruch): formal conditions.
-- Research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.UrhgS97

open NormVM.DeonticCore

/-- The four modelled conditions of UrhG § 97 Abs. 1 (injunction limb) as Boolean facts. -/
structure Section97Facts where
  /-- E1: widerrechtliche Verletzung des Urheberrechts oder eines anderen geschützten Rechts. -/
  unlawfulInfringement : Bool
  /-- E2: der Anspruch wird von dem Verletzten geltend gemacht. -/
  injuredPartyClaimant : Bool
  /-- E3: bei Wiederholungsgefahr. -/
  repetitionDanger : Bool
  /-- E4: wenn eine Zuwiderhandlung erstmalig droht. -/
  firstThreatenedInfringement : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no infringement is present;
    Holds when the infringement, the claimant and one danger alternative hold; otherwise Negated. -/
def section97Verdict (f : Section97Facts) : StatutoryVerdict :=
  if f.unlawfulInfringement then
    (if f.injuredPartyClaimant && (f.repetitionDanger || f.firstThreatenedInfringement)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No unlawful infringement: § 97 Abs. 1 is not engaged. -/
def factsSilent : Section97Facts :=
  { unlawfulInfringement := false, injuredPartyClaimant := true,
    repetitionDanger := true, firstThreatenedInfringement := false }

/-- Infringement by a party who is not the injured party. -/
def factsNotInjured : Section97Facts :=
  { unlawfulInfringement := true, injuredPartyClaimant := false,
    repetitionDanger := true, firstThreatenedInfringement := false }

/-- Infringement by the injured party with repetition danger. -/
def factsRepetition : Section97Facts :=
  { unlawfulInfringement := true, injuredPartyClaimant := true,
    repetitionDanger := true, firstThreatenedInfringement := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section97Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the claimant is not the injured party. -/
theorem negated_witness : section97Verdict factsNotInjured = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: injured party, infringement and repetition danger. -/
theorem holds_witness : section97Verdict factsRepetition = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping repetition danger off (with no first-threat alternative) flips Holds to Negated. -/
theorem boundary_witness :
    section97Verdict factsRepetition = StatutoryVerdict.holds ∧
    section97Verdict { factsRepetition with repetitionDanger := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces the infringement, the claimant and at least one danger alternative. -/
theorem holds_requires_each_element (f : Section97Facts)
    (h : section97Verdict f = StatutoryVerdict.holds) :
    f.unlawfulInfringement = true ∧ f.injuredPartyClaimant = true ∧
    (f.repetitionDanger = true ∨ f.firstThreatenedInfringement = true) := by
  cases f with
  | mk u c r d =>
    cases u <;> cases c <;> cases r <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no unlawful infringement is present. -/
theorem silent_requires_no_infringement (f : Section97Facts)
    (h : section97Verdict f = StatutoryVerdict.silent) :
    f.unlawfulInfringement = false := by
  cases f with
  | mk u c r d =>
    cases u <;> cases c <;> cases r <;> cases d <;> revert h <;> decide

end NormVM.Clusters.UrhgS97
