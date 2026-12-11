import NormVM.DeonticCore

-- VwGO § 94 (Aussetzung bei abhängigem Rechtsverhältnis): formal conditions of one sentence.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS94

open NormVM.DeonticCore

/-- Conditions of VwGO § 94 as Boolean facts about one dispute. -/
structure Section94Facts where
  /-- Trigger: die Entscheidung des Rechtsstreits hängt ganz oder zum Teil vom Bestehen
      oder Nichtbestehen eines Rechtsverhältnisses ab. -/
  decisionDependsOnRelation : Bool
  /-- Alternative 1: das Rechtsverhältnis bildet den Gegenstand eines anderen anhängigen Rechtsstreits. -/
  relationInOtherPendingCase : Bool
  /-- Alternative 2: das Rechtsverhältnis ist von einer Verwaltungsbehörde festzustellen. -/
  relationDeterminedByAuthority : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the decision does not depend on the relationship;
    Holds when it depends on it and the relationship is pending elsewhere or is to be
    determined by an administrative authority; otherwise Negated. -/
def section94Verdict (f : Section94Facts) : StatutoryVerdict :=
  if f.decisionDependsOnRelation then
    (if f.relationInOtherPendingCase || f.relationDeterminedByAuthority
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No dependency of the decision on a legal relationship: § 94 is not engaged. -/
def factsSilent : Section94Facts :=
  { decisionDependsOnRelation := false, relationInOtherPendingCase := false,
    relationDeterminedByAuthority := false }

/-- Dependency present, relationship is the subject of another pending dispute. -/
def factsHoldsPendingCase : Section94Facts :=
  { decisionDependsOnRelation := true, relationInOtherPendingCase := true,
    relationDeterminedByAuthority := false }

/-- Dependency present, relationship is to be determined by an administrative authority,
    no other pending dispute. -/
def factsHoldsAuthority : Section94Facts :=
  { decisionDependsOnRelation := true, relationInOtherPendingCase := false,
    relationDeterminedByAuthority := true }

/-- Dependency present, neither alternative applies. -/
def factsNegated : Section94Facts :=
  { decisionDependsOnRelation := true, relationInOtherPendingCase := false,
    relationDeterminedByAuthority := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section94Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section94Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section94Verdict factsHoldsPendingCase = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the pending-case alternative from present to absent turns
    Holds into Negated. -/
theorem boundary_witness :
    section94Verdict factsHoldsPendingCase = StatutoryVerdict.holds ∧
    section94Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Holds forces the trigger and at least one of the two alternatives. -/
theorem holds_requires_trigger_and_alternative (f : Section94Facts)
    (h : section94Verdict f = StatutoryVerdict.holds) :
    f.decisionDependsOnRelation = true ∧
    (f.relationInOtherPendingCase = true ∨ f.relationDeterminedByAuthority = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the decision does not depend on the relationship. -/
theorem silent_requires_no_dependency (f : Section94Facts)
    (h : section94Verdict f = StatutoryVerdict.silent) :
    f.decisionDependsOnRelation = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS94
