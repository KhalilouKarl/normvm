import NormVM.DeonticCore

-- ZPO § 148 Abs. 1 (Aussetzung bei Vorgreiflichkeit): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.ZpoS148

open NormVM.DeonticCore

/-- Conditions of ZPO § 148 Abs. 1 as Boolean facts about one pending action. -/
structure Section148Facts where
  /-- Trigger: die Entscheidung des Rechtsstreits hängt ganz oder zum Teil vom Bestehen
      oder Nichtbestehen eines Rechtsverhältnisses ab. -/
  dependsOnLegalRelation : Bool
  /-- Erste Alternative: das Rechtsverhältnis bildet den Gegenstand eines anderen anhängigen
      Rechtsstreits. -/
  subjectOfOtherPendingDispute : Bool
  /-- Zweite Alternative: das Rechtsverhältnis ist von einer Verwaltungsbehörde festzustellen. -/
  toBeDeterminedByAuthority : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the decision does not depend on the legal relationship;
    Holds when the decision depends on it and the relationship is either the subject of another
    pending dispute or is to be determined by an administrative authority; otherwise Negated. -/
def section148Verdict (f : Section148Facts) : StatutoryVerdict :=
  if f.dependsOnLegalRelation then
    (if f.subjectOfOtherPendingDispute || f.toBeDeterminedByAuthority
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No dependence on the legal relationship: § 148 Abs. 1 is not engaged. -/
def factsSilent : Section148Facts :=
  { dependsOnLegalRelation := false, subjectOfOtherPendingDispute := false,
    toBeDeterminedByAuthority := false }

/-- Dependence, and the relationship is the subject of another pending dispute
    (first alternative). -/
def factsHoldsPending : Section148Facts :=
  { dependsOnLegalRelation := true, subjectOfOtherPendingDispute := true,
    toBeDeterminedByAuthority := false }

/-- Dependence, and no alternative applies. -/
def factsNegated : Section148Facts :=
  { dependsOnLegalRelation := true, subjectOfOtherPendingDispute := false,
    toBeDeterminedByAuthority := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section148Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section148Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section148Verdict factsHoldsPending = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the first alternative (other pending dispute) from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section148Verdict factsHoldsPending = StatutoryVerdict.holds ∧
    section148Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section148Facts)
    (h : section148Verdict f = StatutoryVerdict.holds) :
    f.dependsOnLegalRelation = true ∧
    (f.subjectOfOtherPendingDispute = true ∨ f.toBeDeterminedByAuthority = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the decision does not depend on the legal relationship. -/
theorem silent_requires_no_dependence (f : Section148Facts)
    (h : section148Verdict f = StatutoryVerdict.silent) :
    f.dependsOnLegalRelation = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.ZpoS148
