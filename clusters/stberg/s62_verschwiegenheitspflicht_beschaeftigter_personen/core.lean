import NormVM.DeonticCore

-- StBerG § 62 Satz 1 with the Satz 2 exception: formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StbergS62

open NormVM.DeonticCore

/-- Conditions of StBerG § 62 Satz 1 to 2 as Boolean facts about one person. -/
structure Section62Facts where
  /-- Trigger: die Person ist von dem Steuerberater beschäftigt oder steht nach Satz 3 gleich. -/
  inScopePerson : Bool
  /-- Satz 2: die Person ist angestellt. -/
  angestelltePerson : Bool
  /-- Satz 2: die Person unterliegt im Hinblick auf die Verschwiegenheitspflicht den gleichen Anforderungen. -/
  sameConfidentialityStandard : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the person is not in scope of Satz 1;
    Holds when the person is in scope and the Satz 2 exception does not apply;
    Negated when the person is in scope and the exception applies. -/
def section62Verdict (f : Section62Facts) : StatutoryVerdict :=
  if f.inScopePerson then
    (if f.angestelltePerson && f.sameConfidentialityStandard
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

/-- Person outside the scope of Satz 1: not engaged. -/
def factsSilent : Section62Facts :=
  { inScopePerson := false, angestelltePerson := false, sameConfidentialityStandard := false }

/-- Person outside the scope with the exception elements set: still not engaged. -/
def factsSilentWithException : Section62Facts :=
  { inScopePerson := false, angestelltePerson := true, sameConfidentialityStandard := true }

/-- In-scope person who is neither an employee under the same standard: Satz 1 applies. -/
def factsHolds : Section62Facts :=
  { inScopePerson := true, angestelltePerson := false, sameConfidentialityStandard := false }

/-- In-scope employee subject to the same confidentiality standard: the Satz 2 exception applies. -/
def factsNegated : Section62Facts :=
  { inScopePerson := true, angestelltePerson := true, sameConfidentialityStandard := true }

/-- Only one exception element set (employee, not under the same standard): Satz 1 applies. -/
def factsEmployeeOnly : Section62Facts :=
  { inScopePerson := true, angestelltePerson := true, sameConfidentialityStandard := false }

/-- Only the same-standard element set (not an employee): Satz 1 applies. -/
def factsSameStandardOnly : Section62Facts :=
  { inScopePerson := true, angestelltePerson := false, sameConfidentialityStandard := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section62Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section62Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section62Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the same-standard element from set to unset turns Negated into Holds
    (the Satz 2 exception needs both elements). -/
theorem boundary_witness :
    section62Verdict factsNegated = StatutoryVerdict.negated ∧
    section62Verdict factsEmployeeOnly = StatutoryVerdict.holds := by
  decide

/-- Holds forces the scope trigger and the absence of the joint Satz 2 exception. -/
theorem holds_requires_all_elements (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.holds) :
    f.inScopePerson = true ∧
    ¬ (f.angestelltePerson = true ∧ f.sameConfidentialityStandard = true) := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the person is not in scope of Satz 1. -/
theorem silent_requires_no_scope (f : Section62Facts)
    (h : section62Verdict f = StatutoryVerdict.silent) :
    f.inScopePerson = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.StbergS62
