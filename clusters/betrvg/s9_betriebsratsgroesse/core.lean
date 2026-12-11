import NormVM.DeonticCore

-- BetrVG § 9 (Betriebsratsgröße): seat-count steps as printed in the pinned slice (5 to 3.500 employees).
-- Scientific research artifact. Provides no legal or tax advice. See literate.norm.md.

namespace NormVM.Clusters.BetrvgS9Betriebsratsgroesse

open NormVM.DeonticCore

/-- Facts for one works council: eligible employees and the stated council size. -/
structure BetrvgS9Facts where
  /-- Wahlberechtigte Arbeitnehmer (in der Regel). -/
  eligibleEmployees : Int
  /-- Stated number of Betriebsrat members. -/
  councilMembers : Int
  deriving DecidableEq, Repr

/-- Step value of the § 9 table as printed in the pinned slice (valid for 5 to 3500 employees). -/
def expectedSeats (n : Int) : Int :=
  if n ≤ 20 then 1
  else if n ≤ 50 then 3
  else if n ≤ 100 then 5
  else if n ≤ 200 then 7
  else if n ≤ 400 then 9
  else if n ≤ 700 then 11
  else if n ≤ 1000 then 13
  else if n ≤ 1500 then 15
  else if n ≤ 2000 then 17
  else if n ≤ 2500 then 19
  else if n ≤ 3000 then 21
  else 23

/-- Three-valued verdict. Silent outside the employee range printed in the slice (5 to 3500);
    Holds when the stated council size equals the step value; otherwise Negated. -/
def betrvgS9Verdict (f : BetrvgS9Facts) : StatutoryVerdict :=
  if decide (5 ≤ f.eligibleEmployees) && decide (f.eligibleEmployees ≤ 3500) then
    (if decide (f.councilMembers = expectedSeats f.eligibleEmployees)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

/-- Below the range printed in the slice: no determination (Silent). -/
def factsBelowRange : BetrvgS9Facts :=
  { eligibleEmployees := 4, councilMembers := 1 }

/-- 21 eligible employees with one member: the step value is 3, so Negated. -/
def factsUnderstaffedCouncil : BetrvgS9Facts :=
  { eligibleEmployees := 21, councilMembers := 1 }

/-- 21 eligible employees with three members: matches the step value. -/
def factsMatchingCouncil : BetrvgS9Facts :=
  { eligibleEmployees := 21, councilMembers := 3 }

/-- Non-empty Silent witness. -/
theorem silent_witness : betrvgS9Verdict factsBelowRange = StatutoryVerdict.silent := by
  decide

/-- Non-empty Negated witness. -/
theorem negated_witness : betrvgS9Verdict factsUnderstaffedCouncil = StatutoryVerdict.negated := by
  decide

/-- Non-empty Holds witness. -/
theorem holds_witness : betrvgS9Verdict factsMatchingCouncil = StatutoryVerdict.holds := by
  decide

/-- Boundary transition at 20 versus 21 eligible employees, with one council member:
    20 employees is Holds (step value 1), 21 employees is Negated (step value 3). -/
theorem boundary_witness :
    betrvgS9Verdict { eligibleEmployees := 20, councilMembers := 1 } = StatutoryVerdict.holds ∧
    betrvgS9Verdict { eligibleEmployees := 21, councilMembers := 1 } = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.BetrvgS9Betriebsratsgroesse
