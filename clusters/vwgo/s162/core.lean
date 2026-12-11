import NormVM.DeonticCore

-- VwGO § 162 Abs. 2 Satz 2 (Erstattungsfähigkeit im Vorverfahren).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.VwgoS162

open NormVM.DeonticCore

/-- The two elements of § 162 Abs. 2 Satz 2 as Boolean facts about one proceeding. -/
structure Section162Facts where
  /-- E1: ein Vorverfahren hat geschwebt. -/
  preProcedureHeld : Bool
  /-- E2: das Gericht hat die Zuziehung eines Bevollmächtigten für das Vorverfahren für notwendig erklärt. -/
  courtDeclaredNecessary : Bool
  deriving DecidableEq, Repr

/-- Three-valued verdict. Silent when no Vorverfahren has taken place;
    Holds only when the court has declared the representative necessary; otherwise Negated. -/
def section162Verdict (f : Section162Facts) : StatutoryVerdict :=
  if f.preProcedureHeld then
    (if f.courtDeclaredNecessary then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No Vorverfahren: the sentence is not engaged. -/
def factsSilent : Section162Facts :=
  { preProcedureHeld := false, courtDeclaredNecessary := false }

/-- Vorverfahren without a necessity declaration by the court. -/
def factsNegated : Section162Facts :=
  { preProcedureHeld := true, courtDeclaredNecessary := false }

/-- Vorverfahren with a necessity declaration by the court. -/
def factsHolds : Section162Facts :=
  { preProcedureHeld := true, courtDeclaredNecessary := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section162Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : section162Verdict factsNegated = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : section162Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition: the court declaration alone flips Negated to Holds,
    with the Vorverfahren element fixed at true. -/
theorem boundary_witness :
    factsNegated.preProcedureHeld = factsHolds.preProcedureHeld ∧
    factsNegated.courtDeclaredNecessary = false ∧
    factsHolds.courtDeclaredNecessary = true ∧
    section162Verdict factsNegated = StatutoryVerdict.negated ∧
    section162Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Holds forces both elements. -/
theorem holds_requires_all_elements (f : Section162Facts)
    (h : section162Verdict f = StatutoryVerdict.holds) :
    f.preProcedureHeld = true ∧ f.courtDeclaredNecessary = true := by
  cases f with
  | mk p c =>
    cases p <;> cases c <;> revert h <;> decide

/-- Silent is reached only when no Vorverfahren has taken place. -/
theorem silent_requires_no_pre_procedure (f : Section162Facts)
    (h : section162Verdict f = StatutoryVerdict.silent) :
    f.preProcedureHeld = false := by
  cases f with
  | mk p c =>
    cases p <;> cases c <;> revert h <;> decide

end NormVM.Clusters.VwgoS162
