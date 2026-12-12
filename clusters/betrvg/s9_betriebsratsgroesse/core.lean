import NormVM.DeonticCore

-- BetrVG § 9 (Betriebsratsgröße): seat-count steps as printed in the pinned slice.
-- Eligible employees (wahlberechtigte Arbeitnehmer) select the step for counts up to 50;
-- from 51 eligible employees the upper bounds count all employees (Arbeitnehmer).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS9Betriebsratsgroesse

open NormVM.DeonticCore

/-- Facts for one works council: eligible employees, total employees, and the stated council size. -/
structure BetrvgS9Facts where
  /-- Wahlberechtigte Arbeitnehmer (in der Regel). Selects the step for 5 to 50. -/
  eligibleEmployees : Int
  /-- Arbeitnehmer in total. Selects the step for 51 and above. -/
  totalEmployees : Int
  /-- Stated number of Betriebsrat members. -/
  councilMembers : Int
  deriving DecidableEq, Repr

/-- Step value of the § 9 table as printed in the pinned slice.
    Rows 1 and 2 test the eligible count; rows 3 to 13 test the total count.
    `none` means no row applies: fewer than 5 eligible employees, or more than 3.500 total. -/
def expectedSeats (eligible total : Int) : Option Int :=
  if eligible < 5 then none
  else if eligible ≤ 20 then some 1
  else if eligible ≤ 50 then some 3
  else if total ≤ 100 then some 5
  else if total ≤ 200 then some 7
  else if total ≤ 400 then some 9
  else if total ≤ 700 then some 11
  else if total ≤ 1000 then some 13
  else if total ≤ 1500 then some 15
  else if total ≤ 2000 then some 17
  else if total ≤ 2500 then some 19
  else if total ≤ 3000 then some 21
  else if total ≤ 3500 then some 23
  else none

/-- Three-valued verdict. Silent when no row of the printed table applies;
    Holds when the stated council size equals the step value; otherwise Negated. -/
def betrvgS9Verdict (f : BetrvgS9Facts) : StatutoryVerdict :=
  match expectedSeats f.eligibleEmployees f.totalEmployees with
  | none => StatutoryVerdict.silent
  | some seats =>
    if decide (f.councilMembers = seats) then StatutoryVerdict.holds else StatutoryVerdict.negated

/-- Below the range printed in the slice: no determination (Silent). -/
def factsBelowRange : BetrvgS9Facts :=
  { eligibleEmployees := 4, totalEmployees := 4, councilMembers := 1 }

/-- 21 eligible employees with one member: the step value is 3, so Negated. -/
def factsUnderstaffedCouncil : BetrvgS9Facts :=
  { eligibleEmployees := 21, totalEmployees := 21, councilMembers := 1 }

/-- 21 eligible employees with three members: matches the step value. -/
def factsMatchingCouncil : BetrvgS9Facts :=
  { eligibleEmployees := 21, totalEmployees := 21, councilMembers := 3 }

/-- Above the range printed in the slice (3.501 total employees): no determination (Silent). -/
def factsAboveRange : BetrvgS9Facts :=
  { eligibleEmployees := 3000, totalEmployees := 3501, councilMembers := 23 }

/-- Non-empty Silent witness. -/
theorem silent_witness : betrvgS9Verdict factsBelowRange = StatutoryVerdict.silent := by
  decide

/-- Silent witness above the printed range. -/
theorem silent_above_range_witness : betrvgS9Verdict factsAboveRange = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : betrvgS9Verdict factsUnderstaffedCouncil = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : betrvgS9Verdict factsMatchingCouncil = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 20 versus 21 eligible employees, with one council member
    (total equals eligible in both cases):
    20 employees is Holds (step value 1), 21 employees is Negated (step value 3). -/
theorem boundary_witness :
    betrvgS9Verdict { eligibleEmployees := 20, totalEmployees := 20, councilMembers := 1 }
      = StatutoryVerdict.holds ∧
    betrvgS9Verdict { eligibleEmployees := 21, totalEmployees := 21, councilMembers := 1 }
      = StatutoryVerdict.negated := by
  decide

/-- Total-count boundary at 51 and above: 100 eligible and 101 total employees.
    The total of 101 selects the step for 101 to 200 (7 members), not for up to 100 (5 members).
    With 7 members the verdict is Holds; with 5 members it is Negated. -/
theorem total_boundary_witness :
    betrvgS9Verdict { eligibleEmployees := 100, totalEmployees := 101, councilMembers := 7 }
      = StatutoryVerdict.holds ∧
    betrvgS9Verdict { eligibleEmployees := 100, totalEmployees := 101, councilMembers := 5 }
      = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.BetrvgS9Betriebsratsgroesse
