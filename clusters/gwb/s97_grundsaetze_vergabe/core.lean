import NormVM.DeonticCore

-- GWB § 97 Abs. 2 (Gleichbehandlung der Teilnehmer an einem Vergabeverfahren).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.GwbS97

open NormVM.DeonticCore

/-- Condition facts of GWB § 97 Abs. 2 about one procurement situation. -/
structure Section97Abs2Facts where
  /-- Teilnehmer an einem Vergabeverfahren. -/
  participantInProcedure : Bool
  /-- Ungleichbehandlung ist unionsrechtlich geboten. -/
  unionLawRequired : Bool
  /-- Ungleichbehandlung ist unionsrechtlich gestattet. -/
  unionLawPermitted : Bool
  /-- Ungleichbehandlung ist aufgrund eines Bundesgesetzes geboten. -/
  federalLawRequired : Bool
  /-- Ungleichbehandlung ist aufgrund eines Bundesgesetzes gestattet. -/
  federalLawPermitted : Bool
  deriving DecidableEq, Repr

/-- True when at least one of the four statutory exception alternatives holds. -/
def Section97Abs2Facts.anyException (f : Section97Abs2Facts) : Bool :=
  f.unionLawRequired || f.unionLawPermitted || f.federalLawRequired || f.federalLawPermitted

/-- Three-valued verdict. Silent when no participant is present;
    Holds when a participant is present and no exception applies;
    Negated when a participant is present and at least one exception applies. -/
def section97Abs2Verdict (f : Section97Abs2Facts) : StatutoryVerdict :=
  if f.participantInProcedure then
    (if f.anyException then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Base Holds vector: a participant, no exception. -/
def factsHolds : Section97Abs2Facts :=
  { participantInProcedure := true, unionLawRequired := false, unionLawPermitted := false,
    federalLawRequired := false, federalLawPermitted := false }

/-- Silent vector: no participant. -/
def factsSilent : Section97Abs2Facts :=
  { participantInProcedure := false, unionLawRequired := false, unionLawPermitted := false,
    federalLawRequired := false, federalLawPermitted := false }

/-- Negated vector: a participant and an EU-law requirement of unequal treatment. -/
def factsNegated : Section97Abs2Facts :=
  { participantInProcedure := true, unionLawRequired := true, unionLawPermitted := false,
    federalLawRequired := false, federalLawPermitted := false }

/-- Negated vector differing from factsHolds only in the federal-law permission. -/
def factsFederalPermitted : Section97Abs2Facts :=
  { participantInProcedure := true, unionLawRequired := false, unionLawPermitted := false,
    federalLawRequired := false, federalLawPermitted := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section97Abs2Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section97Abs2Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section97Abs2Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping only the federal-law permission turns Holds into Negated. -/
theorem boundary_witness :
    section97Abs2Verdict factsHolds = StatutoryVerdict.holds ∧
    section97Abs2Verdict factsFederalPermitted = StatutoryVerdict.negated ∧
    factsHolds.federalLawPermitted = false ∧
    factsFederalPermitted.federalLawPermitted = true := by
  decide

/-- Holds forces a participant and the absence of all four exception alternatives. -/
theorem holds_requires_participant_and_no_exception (f : Section97Abs2Facts)
    (h : section97Abs2Verdict f = StatutoryVerdict.holds) :
    f.participantInProcedure = true ∧ f.unionLawRequired = false ∧
    f.unionLawPermitted = false ∧ f.federalLawRequired = false ∧
    f.federalLawPermitted = false := by
  cases f with
  | mk p a b c d =>
    cases p <;> cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no participant is present. -/
theorem silent_requires_no_participant (f : Section97Abs2Facts)
    (h : section97Abs2Verdict f = StatutoryVerdict.silent) :
    f.participantInProcedure = false := by
  cases f with
  | mk p a b c d =>
    cases p <;> cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.GwbS97
