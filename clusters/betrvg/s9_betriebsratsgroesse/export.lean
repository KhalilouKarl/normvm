import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 9 works-council size cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS9Betriebsratsgroesse.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s9_betriebsratsgroesse"
def statutoryCitation : String := "BetrVG § 9"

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

/-- Verdict from the eligible count and the stated council size, in the same logic as core.lean. -/
def evalVerdict (eligibleEmployees councilMembers : Int) : StatutoryVerdict :=
  if decide (5 ≤ eligibleEmployees) && decide (eligibleEmployees ≤ 3500) then
    (if decide (councilMembers = expectedSeats eligibleEmployees)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness : evalVerdict 21 3 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness : evalVerdict 21 1 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness : evalVerdict 4 1 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BetrvgS9Betriebsratsgroesse.Export
