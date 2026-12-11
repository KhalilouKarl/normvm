import NormVM.DeonticCore

-- StBerG § 4b Abs. 1 Satz 1 Nr. 1/Nr. 2 and Satz 2 (Hilfeleistung in Steuersachen durch Vereinigungen und Prüfungsverbände).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS4b

open NormVM.DeonticCore

/-- Conditions of StBerG § 4b Abs. 1 as Boolean facts about one help relation. -/
structure Section4bFacts where
  /-- Trigger: geschäftsmäßige Hilfeleistung in Steuersachen für Mitglieder oder Mitglieder angehöriger Vereinigungen. -/
  taxHelpForMembers : Bool
  /-- Satz 1 Nr. 1 oder Nr. 2: die Stelle gehört zu den genannten Stellen. -/
  listedBody : Bool
  /-- Satz 2: im Rahmen des satzungsmäßigen Aufgabenbereichs und nicht von übergeordneter Bedeutung. -/
  withinStatutoryScope : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no commercial tax help for members is given;
    Holds only when the listed body and the statutory scope conditions also hold;
    otherwise Negated. -/
def section4bVerdict (f : Section4bFacts) : StatutoryVerdict :=
  if f.taxHelpForMembers then
    (if f.listedBody && f.withinStatutoryScope then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No commercial tax help for members: § 4b Abs. 1 is not engaged. -/
def factsSilent : Section4bFacts :=
  { taxHelpForMembers := false, listedBody := false, withinStatutoryScope := false }

/-- Help for members by a listed body, within the statutory task area (all conditions met). -/
def factsHolds : Section4bFacts :=
  { taxHelpForMembers := true, listedBody := true, withinStatutoryScope := true }

/-- Help for members by a body that is not a listed entity, and outside the statutory task area. -/
def factsMultiFail : Section4bFacts :=
  { taxHelpForMembers := true, listedBody := false, withinStatutoryScope := false }

/-- Non-empty Silent witness. -/
theorem silent_witness : section4bVerdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section4bVerdict factsMultiFail = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section4bVerdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the scope condition from present to absent turns Holds into Negated. -/
theorem boundary_witness :
    section4bVerdict factsHolds = StatutoryVerdict.holds ∧
    section4bVerdict { factsHolds with withinStatutoryScope := false } = StatutoryVerdict.negated := by
  decide

/-- Holds forces every condition of Abs. 1 (trigger, listed body and statutory scope). -/
theorem holds_requires_all_elements (f : Section4bFacts)
    (h : section4bVerdict f = StatutoryVerdict.holds) :
    f.taxHelpForMembers = true ∧ f.listedBody = true ∧ f.withinStatutoryScope = true := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no commercial tax help for members is given. -/
theorem silent_requires_no_trigger (f : Section4bFacts)
    (h : section4bVerdict f = StatutoryVerdict.silent) :
    f.taxHelpForMembers = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS4b
