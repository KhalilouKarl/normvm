import NormVM.DeonticCore

-- VwGO § 155 Abs. 1 (teilweises Obsiegen und Unterliegen): formal cost-split condition.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS155

open NormVM.DeonticCore

/-- The two elements of VwGO § 155 Abs. 1 Satz 1 as Boolean facts about one proceeding. -/
structure Section155Facts where
  /-- Trigger: ein Beteiligter obsiegt teils und unterliegt teils. -/
  mixedOutcome : Bool
  /-- Die betroffene Person ist ein Beteiligter. -/
  isBeteiligter : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 155 Abs. 1 verdict. Silent when the outcome is not mixed;
    Holds when the outcome is mixed and the person is a Beteiligter; otherwise Negated. -/
def section155Verdict (f : Section155Facts) : StatutoryVerdict :=
  if f.mixedOutcome then
    (if f.isBeteiligter then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No mixed outcome: § 155 Abs. 1 is not engaged. -/
def factsSilent : Section155Facts :=
  { mixedOutcome := false, isBeteiligter := true }

/-- Mixed outcome, but the person is not a Beteiligter. -/
def factsNonParty : Section155Facts :=
  { mixedOutcome := true, isBeteiligter := false }

/-- Mixed outcome for a Beteiligter. -/
def factsMixedParty : Section155Facts :=
  { mixedOutcome := true, isBeteiligter := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section155Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: a mixed outcome for a person who is not a Beteiligter. -/
theorem negated_witness : section155Verdict factsNonParty = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: a mixed outcome for a Beteiligter. -/
theorem holds_witness : section155Verdict factsMixedParty = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: flipping the Beteiligter element alone turns Negated into Holds. -/
theorem boundary_witness :
    section155Verdict factsNonParty = StatutoryVerdict.negated ∧
    section155Verdict factsMixedParty = StatutoryVerdict.holds ∧
    factsMixedParty.isBeteiligter = true ∧ factsNonParty.isBeteiligter = false := by
  decide

/-- Second boundary: flipping the mixed-outcome trigger alone turns Holds into Silent. -/
theorem trigger_boundary_witness :
    section155Verdict factsMixedParty = StatutoryVerdict.holds ∧
    section155Verdict { factsMixedParty with mixedOutcome := false } = StatutoryVerdict.silent := by
  decide

/-- Holds forces both elements of § 155 Abs. 1 Satz 1. -/
theorem holds_requires_all_elements (f : Section155Facts)
    (h : section155Verdict f = StatutoryVerdict.holds) :
    f.mixedOutcome = true ∧ f.isBeteiligter = true := by
  cases f with
  | mk m b =>
    cases m <;> cases b <;> revert h <;> decide

/-- Silent is reached only when the outcome is not mixed. -/
theorem silent_requires_no_mixed_outcome (f : Section155Facts)
    (h : section155Verdict f = StatutoryVerdict.silent) :
    f.mixedOutcome = false := by
  cases f with
  | mk m b =>
    cases m <;> cases b <;> revert h <;> decide

end NormVM.Clusters.VwgoS155
