import NormVM.DeonticCore

-- FGO § 126 Abs. 4: dismissal of the revision when the grounds show a violation
-- of existing law but the decision is correct for other reasons.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FgoS126

open NormVM.DeonticCore

/-- The two conditions of § 126 Abs. 4 as Boolean facts about one revision decision. -/
structure Section126Facts where
  /-- E1: Die Entscheidungsgründe ergeben eine Verletzung des bestehenden Rechts. -/
  rechtsverletzungInGruenden : Bool
  /-- E2: Die Entscheidung stellt sich aus anderen Gründen als richtig dar. -/
  richtigAusAnderenGruenden : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when E1 is false (norm not engaged);
    Holds when E1 and E2 both hold; otherwise Negated. -/
def section126Verdict (f : Section126Facts) : StatutoryVerdict :=
  if f.rechtsverletzungInGruenden then
    (if f.richtigAusAnderenGruenden then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No violation in the grounds: Abs. 4 is not engaged. -/
def factsSilent : Section126Facts :=
  { rechtsverletzungInGruenden := false, richtigAusAnderenGruenden := false }

/-- Violation in the grounds, but the decision is not correct for other reasons. -/
def factsWrongResult : Section126Facts :=
  { rechtsverletzungInGruenden := true, richtigAusAnderenGruenden := false }

/-- Violation in the grounds, and the decision is correct for other reasons. -/
def factsCorrectOtherwise : Section126Facts :=
  { rechtsverletzungInGruenden := true, richtigAusAnderenGruenden := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section126Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section126Verdict factsWrongResult = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section126Verdict factsCorrectOtherwise = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping E2 alone from false to true, with E1 held at true,
    turns Negated into Holds. -/
theorem boundary_witness :
    section126Verdict factsWrongResult = StatutoryVerdict.negated ∧
    section126Verdict factsCorrectOtherwise = StatutoryVerdict.holds := by
  decide

/-- Holds forces both elements. -/
theorem holds_requires_all_elements (f : Section126Facts)
    (h : section126Verdict f = StatutoryVerdict.holds) :
    f.rechtsverletzungInGruenden = true ∧ f.richtigAusAnderenGruenden = true := by
  cases f with
  | mk a b =>
    cases a <;> cases b <;> revert h <;> decide

/-- Silent is reached only when E1 is absent. -/
theorem silent_requires_no_trigger (f : Section126Facts)
    (h : section126Verdict f = StatutoryVerdict.silent) :
    f.rechtsverletzungInGruenden = false := by
  cases f with
  | mk a b =>
    cases a <;> cases b <;> revert h <;> decide

end NormVM.Clusters.FgoS126
