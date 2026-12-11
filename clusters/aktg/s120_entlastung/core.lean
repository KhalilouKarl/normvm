import NormVM.DeonticCore

-- AktG § 120 Abs. 1 Satz 2 (gesonderte Abstimmung über die Entlastung eines einzelnen Mitglieds):
-- formal conditions. Scientific research artifact. Provides no legal or tax advice.
-- See literate.norm.md.

namespace NormVM.Clusters.AktgS120

open NormVM.DeonticCore

/-- Conditions of AktG § 120 Abs. 1 Satz 2 as Boolean facts about one discharge vote. -/
structure AktgS120Facts where
  /-- Trigger: die Entlastung betrifft ein einzelnes Mitglied. -/
  singleMemberDischarge : Bool
  /-- Alternative 1: die Hauptversammlung beschließt die gesonderte Abstimmung. -/
  hvOrdersSeparateVote : Bool
  /-- Alternative 2: eine Minderheit verlangt sie, deren Anteile zusammen die Schwelle erreichen. -/
  minorityDemandsSeparateVote : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no single-member discharge is at issue;
    Holds when the trigger holds and at least one of the two alternatives holds;
    otherwise Negated. -/
def aktgS120Verdict (f : AktgS120Facts) : StatutoryVerdict :=
  if f.singleMemberDischarge then
    (if f.hvOrdersSeparateVote || f.minorityDemandsSeparateVote
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No single-member discharge: Abs. 1 Satz 2 is not engaged. -/
def factsSilent : AktgS120Facts :=
  { singleMemberDischarge := false, hvOrdersSeparateVote := false,
    minorityDemandsSeparateVote := false }

/-- Single-member discharge, separate vote ordered by the general meeting. -/
def factsHolds : AktgS120Facts :=
  { singleMemberDischarge := true, hvOrdersSeparateVote := true,
    minorityDemandsSeparateVote := false }

/-- Single-member discharge, separate vote demanded by a qualifying minority. -/
def factsMinorityHolds : AktgS120Facts :=
  { singleMemberDischarge := true, hvOrdersSeparateVote := false,
    minorityDemandsSeparateVote := true }

/-- Single-member discharge, neither alternative present: the combined vote applies. -/
def factsNegated : AktgS120Facts :=
  { singleMemberDischarge := true, hvOrdersSeparateVote := false,
    minorityDemandsSeparateVote := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : aktgS120Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : aktgS120Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : aktgS120Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Second Holds witness, through the minority alternative. -/
theorem minority_holds_witness : aktgS120Verdict factsMinorityHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the general-meeting alternative from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    aktgS120Verdict factsHolds = StatutoryVerdict.holds ∧
    aktgS120Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives. -/
theorem holds_requires_trigger_and_alternative (f : AktgS120Facts)
    (h : aktgS120Verdict f = StatutoryVerdict.holds) :
    f.singleMemberDischarge = true ∧
    (f.hvOrdersSeparateVote = true ∨ f.minorityDemandsSeparateVote = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no single-member discharge is at issue. -/
theorem silent_requires_no_trigger (f : AktgS120Facts)
    (h : aktgS120Verdict f = StatutoryVerdict.silent) :
    f.singleMemberDischarge = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.AktgS120
