import NormVM.DeonticCore

-- AGG § 10 Satz 1 und 2: justification test for unequal treatment on grounds of age.
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.AggS10

open NormVM.DeonticCore

/-- The four modelled conditions of AGG § 10 Satz 1 and 2 as Boolean facts. -/
structure Section10Facts where
  /-- E1: unterschiedliche Behandlung wegen des Alters. -/
  ageDifferential : Bool
  /-- E2: objektiv und angemessen. -/
  objectiveAndAppropriate : Bool
  /-- E3: durch ein legitimes Ziel gerechtfertigt. -/
  legitimateAim : Bool
  /-- E4: die Mittel sind angemessen und erforderlich. -/
  meansAppropriateNecessary : Bool
  deriving DecidableEq, Repr

/-- Number of the four § 10 conditions that hold (0 to 4). -/
def Section10Facts.satisfiedCount (f : Section10Facts) : Nat :=
  cond f.ageDifferential 1 0 + cond f.objectiveAndAppropriate 1 0
    + cond f.legitimateAim 1 0 + cond f.meansAppropriateNecessary 1 0

/-- Three-valued § 10 verdict. Silent when no unequal treatment on grounds of age is present;
    Holds only when E1 to E4 all hold; otherwise Negated. -/
def section10Verdict (f : Section10Facts) : StatutoryVerdict :=
  if f.ageDifferential then
    (if f.objectiveAndAppropriate && f.legitimateAim && f.meansAppropriateNecessary
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- No unequal treatment on grounds of age: § 10 is not engaged. -/
def factsSilent : Section10Facts :=
  { ageDifferential := false, objectiveAndAppropriate := true,
    legitimateAim := true, meansAppropriateNecessary := true }

/-- Unequal treatment whose means are not appropriate and necessary (3 of 4). -/
def factsUnjustified : Section10Facts :=
  { ageDifferential := true, objectiveAndAppropriate := true,
    legitimateAim := true, meansAppropriateNecessary := false }

/-- Unequal treatment meeting all four conditions (4 of 4). -/
def factsJustified : Section10Facts :=
  { ageDifferential := true, objectiveAndAppropriate := true,
    legitimateAim := true, meansAppropriateNecessary := true }

/-- Non-empty Silent witness. -/
theorem silent_witness : section10Verdict factsSilent = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness: the means are not appropriate and necessary. -/
theorem negated_witness : section10Verdict factsUnjustified = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness: all four conditions hold. -/
theorem holds_witness : section10Verdict factsJustified = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 3 versus 4 satisfied conditions:
    the means condition flips Negated to Holds. -/
theorem boundary_witness :
    factsUnjustified.satisfiedCount = 3 ∧ factsJustified.satisfiedCount = 4 ∧
    section10Verdict factsUnjustified = StatutoryVerdict.negated ∧
    section10Verdict factsJustified = StatutoryVerdict.holds ∧
    factsJustified.satisfiedCount = factsUnjustified.satisfiedCount + 1 := by
  decide

/-- Holds forces every § 10 condition, including the means test. -/
theorem holds_requires_all_elements (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.holds) :
    f.ageDifferential = true ∧ f.objectiveAndAppropriate = true ∧
    f.legitimateAim = true ∧ f.meansAppropriateNecessary = true := by
  cases f with
  | mk a o l m =>
    cases a <;> cases o <;> cases l <;> cases m <;> revert h <;> decide

/-- Silent is reached only when no unequal treatment on grounds of age is present. -/
theorem silent_requires_no_difference (f : Section10Facts)
    (h : section10Verdict f = StatutoryVerdict.silent) :
    f.ageDifferential = false := by
  cases f with
  | mk a o l m =>
    cases a <;> cases o <;> cases l <;> cases m <;> revert h <;> decide

end NormVM.Clusters.AggS10
