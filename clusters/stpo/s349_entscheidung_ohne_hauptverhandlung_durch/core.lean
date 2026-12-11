import NormVM.DeonticCore

-- StPO § 349 Abs. 2 (Entscheidung durch Beschluss des Revisionsgerichts).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.StpoS349

open NormVM.DeonticCore

/-- The four conditions of StPO § 349 Abs. 2 Satz 1 as Boolean facts about one appeal. -/
structure Section349Facts where
  /-- E1: Antrag der Staatsanwaltschaft (trigger). -/
  antragStaatsanwaltschaft : Bool
  /-- E2: der Antrag ist zu begründen (and is substantiated). -/
  antragBegruendet : Bool
  /-- E3: das Revisionsgericht erachtet die Revision einstimmig. -/
  einstimmigErachtet : Bool
  /-- E4: ... für offensichtlich unbegründet. -/
  offensichtlichUnbegruendet : Bool
  deriving DecidableEq, Repr

/-- Number of the four conditions that hold (0 to 4). -/
def Section349Facts.satisfiedCount (f : Section349Facts) : Nat :=
  cond f.antragStaatsanwaltschaft 1 0 + cond f.antragBegruendet 1 0
    + cond f.einstimmigErachtet 1 0 + cond f.offensichtlichUnbegruendet 1 0

/-- Three-valued verdict. Silent when no Antrag der Staatsanwaltschaft is present;
    Holds only when all four conditions hold; otherwise Negated. -/
def section349Verdict (f : Section349Facts) : StatutoryVerdict :=
  if f.antragStaatsanwaltschaft then
    (if f.antragBegruendet && f.einstimmigErachtet && f.offensichtlichUnbegruendet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No application by the Staatsanwaltschaft: § 349 Abs. 2 is not engaged. -/
def factsSilent : Section349Facts :=
  { antragStaatsanwaltschaft := false, antragBegruendet := false,
    einstimmigErachtet := false, offensichtlichUnbegruendet := false }

/-- Application present, but the court has not reached a unanimous view (3 of 4). -/
def factsNotUnanimous : Section349Facts :=
  { antragStaatsanwaltschaft := true, antragBegruendet := true,
    einstimmigErachtet := false, offensichtlichUnbegruendet := true }

/-- All four conditions present (4 of 4). -/
def factsHolds : Section349Facts :=
  { antragStaatsanwaltschaft := true, antragBegruendet := true,
    einstimmigErachtet := true, offensichtlichUnbegruendet := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section349Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the court is not unanimous. -/
theorem negated_witness : section349Verdict factsNotUnanimous = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions present. -/
theorem holds_witness : section349Verdict factsHolds = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at threshold 3 versus 4 satisfied conditions:
    restoring the unanimity condition flips Negated to Holds. -/
theorem boundary_witness :
    factsNotUnanimous.satisfiedCount = 3 ∧ factsHolds.satisfiedCount = 4 ∧
    section349Verdict factsNotUnanimous = StatutoryVerdict.negated ∧
    section349Verdict factsHolds = StatutoryVerdict.holds ∧
    factsHolds.satisfiedCount = factsNotUnanimous.satisfiedCount + 1 := by
  decide

/-- Holds forces every condition of § 349 Abs. 2 Satz 1. -/
theorem holds_requires_all_elements (f : Section349Facts)
    (h : section349Verdict f = StatutoryVerdict.holds) :
    f.antragStaatsanwaltschaft = true ∧ f.antragBegruendet = true ∧
    f.einstimmigErachtet = true ∧ f.offensichtlichUnbegruendet = true := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

/-- Silent is reached only when no Antrag der Staatsanwaltschaft is present. -/
theorem silent_requires_no_antrag (f : Section349Facts)
    (h : section349Verdict f = StatutoryVerdict.silent) :
    f.antragStaatsanwaltschaft = false := by
  cases f with
  | mk a b c d =>
    cases a <;> cases b <;> cases c <;> cases d <;> revert h <;> decide

end NormVM.Clusters.StpoS349
