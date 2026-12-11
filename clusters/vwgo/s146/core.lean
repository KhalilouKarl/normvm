import NormVM.DeonticCore

-- VwGO § 146 Abs. 1 (Beschwerde gegen Entscheidungen des Verwaltungsgerichts).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS146

open NormVM.DeonticCore

/-- The four elements of VwGO § 146 Abs. 1 as Boolean facts about one decision. -/
structure Vwgo146Facts where
  /-- E1: Entscheidung, die nicht Urteil oder Gerichtsbescheid ist. -/
  nonFinalDecision : Bool
  /-- E2: Entscheidung des Verwaltungsgerichts, des Vorsitzenden oder des Berichterstatters. -/
  issuedByCourtOrJudge : Bool
  /-- E3: Beteiligter oder sonst von der Entscheidung Betroffener. -/
  partyOrAffected : Bool
  /-- E4: soweit nicht in diesem Gesetz etwas anderes bestimmt ist. -/
  noOtherStatutoryRule : Bool
  deriving DecidableEq, Repr

/-- Three-valued § 146 Abs. 1 verdict. Silent when the decision is a judgment or
    default judgment; Holds only when all four elements hold; otherwise Negated. -/
def vwgo146Verdict (f : Vwgo146Facts) : StatutoryVerdict :=
  if f.nonFinalDecision then
    (if f.issuedByCourtOrJudge && f.partyOrAffected && f.noOtherStatutoryRule
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- A judgment: § 146 Abs. 1 is not engaged. -/
def factsJudgment : Vwgo146Facts :=
  { nonFinalDecision := false, issuedByCourtOrJudge := true,
    partyOrAffected := true, noOtherStatutoryRule := true }

/-- Interlocutory order of the court, open to a party, no other rule displacing it (4 of 4). -/
def factsAppealable : Vwgo146Facts :=
  { nonFinalDecision := true, issuedByCourtOrJudge := true,
    partyOrAffected := true, noOtherStatutoryRule := true }

/-- Same order as factsAppealable, but the complainant is neither a party nor affected (3 of 4). -/
def factsNoStanding : Vwgo146Facts :=
  { nonFinalDecision := true, issuedByCourtOrJudge := true,
    partyOrAffected := false, noOtherStatutoryRule := true }

/-- Non-empty Silent witness: a judgment is outside Abs. 1. -/
theorem silent_witness : vwgo146Verdict factsJudgment = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: an interlocutory order without a party or affected person. -/
theorem negated_witness : vwgo146Verdict factsNoStanding = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: an interlocutory order with all four elements. -/
theorem holds_witness : vwgo146Verdict factsAppealable = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the two inputs differ only in E3 (party or affected),
    and the verdict flips from Negated to Holds. -/
theorem boundary_witness :
    factsNoStanding.partyOrAffected = false ∧ factsAppealable.partyOrAffected = true ∧
    factsNoStanding.nonFinalDecision = factsAppealable.nonFinalDecision ∧
    factsNoStanding.issuedByCourtOrJudge = factsAppealable.issuedByCourtOrJudge ∧
    factsNoStanding.noOtherStatutoryRule = factsAppealable.noOtherStatutoryRule ∧
    vwgo146Verdict factsNoStanding = StatutoryVerdict.negated ∧
    vwgo146Verdict factsAppealable = StatutoryVerdict.holds := by
  decide

/-- Holds forces every § 146 Abs. 1 element. -/
theorem holds_requires_all_elements (f : Vwgo146Facts)
    (h : vwgo146Verdict f = StatutoryVerdict.holds) :
    f.nonFinalDecision = true ∧ f.issuedByCourtOrJudge = true ∧
    f.partyOrAffected = true ∧ f.noOtherStatutoryRule = true := by
  cases f with
  | mk n i p o => cases n <;> cases i <;> cases p <;> cases o <;> revert h <;> decide

/-- Silent is reached only when the decision is a judgment or default judgment. -/
theorem silent_requires_judgment (f : Vwgo146Facts)
    (h : vwgo146Verdict f = StatutoryVerdict.silent) :
    f.nonFinalDecision = false := by
  cases f with
  | mk n i p o => cases n <;> cases i <;> cases p <;> cases o <;> revert h <;> decide

end NormVM.Clusters.VwgoS146
