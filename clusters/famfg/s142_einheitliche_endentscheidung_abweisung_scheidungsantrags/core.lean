import NormVM.DeonticCore

-- FamFG § 142 Abs. 2 Satz 1 and Satz 2 (Folgesachen nach Abweisung des Scheidungsantrags): formal conditions.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.FamfgS142

open NormVM.DeonticCore

/-- Conditions of FamFG § 142 Abs. 2 as Boolean facts about one Folgesache. -/
structure Section142Facts where
  /-- Trigger: der Scheidungsantrag wird abgewiesen. -/
  divorcePetitionDismissed : Bool
  /-- Satz 2: Ausnahme, es handelt sich um eine Folgesache nach § 137 Abs. 3. -/
  folgesache137Abs3 : Bool
  /-- Satz 2: Ausnahme, ein Beteiligter hat vor der Entscheidung ausdrücklich erklärt, die Folgesache fortführen zu wollen. -/
  continuationDeclared : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when the petition is not dismissed;
    Holds only when no exception of Satz 2 applies;
    otherwise Negated. -/
def section142Verdict (f : Section142Facts) : StatutoryVerdict :=
  if f.divorcePetitionDismissed then
    (if !f.folgesache137Abs3 && !f.continuationDeclared
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No dismissal of the divorce petition: § 142 Abs. 2 is not engaged. -/
def factsSilent : Section142Facts :=
  { divorcePetitionDismissed := false, folgesache137Abs3 := false, continuationDeclared := false }

/-- Dismissal, Folgesache not excepted under § 137 Abs. 3, no declaration to continue. -/
def factsHolds : Section142Facts :=
  { divorcePetitionDismissed := true, folgesache137Abs3 := false, continuationDeclared := false }

/-- Dismissal, but the Folgesache falls under § 137 Abs. 3. -/
def factsExcluded137 : Section142Facts :=
  { divorcePetitionDismissed := true, folgesache137Abs3 := true, continuationDeclared := false }

/-- Dismissal with both exceptions present. -/
def factsMultiExcept : Section142Facts :=
  { divorcePetitionDismissed := true, folgesache137Abs3 := true, continuationDeclared := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section142Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section142Verdict factsMultiExcept = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section142Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary: flipping only the § 137 Abs. 3 exception from absent to present
    turns Holds into Negated. -/
theorem boundary_witness :
    section142Verdict factsHolds = StatutoryVerdict.holds ∧
    section142Verdict factsExcluded137 = StatutoryVerdict.negated := by
  decide

/-- Holds forces the dismissal and the absence of both exceptions of Satz 2. -/
theorem holds_requires_all_elements (f : Section142Facts)
    (h : section142Verdict f = StatutoryVerdict.holds) :
    f.divorcePetitionDismissed = true ∧ f.folgesache137Abs3 = false ∧
    f.continuationDeclared = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

/-- Silent is reached only when the divorce petition is not dismissed. -/
theorem silent_requires_no_dismissal (f : Section142Facts)
    (h : section142Verdict f = StatutoryVerdict.silent) :
    f.divorcePetitionDismissed = false := by
  cases f with
  | mk a b c =>
    cases a <;> cases b <;> cases c <;> revert h <;> decide

end NormVM.Clusters.FamfgS142
