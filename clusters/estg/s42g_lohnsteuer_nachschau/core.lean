import NormVM.DeonticCore

-- EStG § 42g Abs. 3 Satz 1 (Vorlage auf Verlangen bei der Lohnsteuer-Nachschau): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.EstgS42g

open NormVM.DeonticCore

/-- Conditions of EStG § 42g Abs. 3 Satz 1 as Boolean facts about one Nachschau request. -/
structure Section42gFacts where
  /-- Trigger: der mit der Nachschau Beauftragte verlangt die Vorlage. -/
  onDemandByAuditor : Bool
  /-- Die verlangten Unterlagen oder Auskünfte betreffen die der Nachschau unterliegenden Sachverhalte. -/
  requestedItemsConcernNachschauFacts : Bool
  /-- Die Vorlage oder Auskunft ist zur Feststellung einer steuerlichen Erheblichkeit zweckdienlich. -/
  zweckdienlichForSteuerlicheErheblichkeit : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no production is requested on demand;
    Holds only when every condition holds; otherwise Negated. -/
def section42gVerdict (f : Section42gFacts) : StatutoryVerdict :=
  if f.onDemandByAuditor then
    (if f.requestedItemsConcernNachschauFacts && f.zweckdienlichForSteuerlicheErheblichkeit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No demand: § 42g Abs. 3 Satz 1 is not engaged. -/
def factsSilent : Section42gFacts :=
  { onDemandByAuditor := false, requestedItemsConcernNachschauFacts := false,
    zweckdienlichForSteuerlicheErheblichkeit := false }

/-- Demand with all conditions met. -/
def factsHolds : Section42gFacts :=
  { onDemandByAuditor := true, requestedItemsConcernNachschauFacts := true,
    zweckdienlichForSteuerlicheErheblichkeit := true }

/-- Demand where the scope and the expedience conditions both fail. -/
def factsMultiFail : Section42gFacts :=
  { onDemandByAuditor := true, requestedItemsConcernNachschauFacts := false,
    zweckdienlichForSteuerlicheErheblichkeit := false }

/-- Same demand as factsHolds, but the production is not expedient for determining tax relevance. -/
def factsNotZweckdienlich : Section42gFacts :=
  { onDemandByAuditor := true, requestedItemsConcernNachschauFacts := true,
    zweckdienlichForSteuerlicheErheblichkeit := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section42gVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section42gVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section42gVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the expedience condition from present to absent
    turns Holds into Negated. -/
theorem boundary_witness :
    section42gVerdict factsHolds = StatutoryVerdict.holds ∧
    section42gVerdict factsNotZweckdienlich = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 3 Satz 1. -/
theorem holds_requires_all_elements (f : Section42gFacts)
    (h : section42gVerdict f = StatutoryVerdict.holds) :
    f.onDemandByAuditor = true ∧ f.requestedItemsConcernNachschauFacts = true ∧
    f.zweckdienlichForSteuerlicheErheblichkeit = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no production is requested on demand. -/
theorem silent_requires_demand (f : Section42gFacts)
    (h : section42gVerdict f = StatutoryVerdict.silent) :
    f.onDemandByAuditor = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.EstgS42g
