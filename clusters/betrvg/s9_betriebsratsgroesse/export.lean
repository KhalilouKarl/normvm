import NormVM.DeonticCore

-- Public verified interface for the BetrVG § 9 works-council size cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BetrvgS9Betriebsratsgroesse.Export

open NormVM.DeonticCore

def clusterId : String := "betrvg_s9_betriebsratsgroesse"
def statutoryCitation : String := "BetrVG § 9"

/-- Step value of the § 9 table as printed in the pinned slice. Same rows as core.lean. -/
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

/-- Verdict from the eligible count, the total employee count and the stated council size,
    in the same logic as core.lean (same input order as BetrvgS9Facts). -/
def evalVerdict (eligibleEmployees totalEmployees councilMembers : Int) : StatutoryVerdict :=
  match expectedSeats eligibleEmployees totalEmployees with
  | none => StatutoryVerdict.silent
  | some seats =>
    if decide (councilMembers = seats) then StatutoryVerdict.holds else StatutoryVerdict.negated

theorem export_holds_witness : evalVerdict 21 21 3 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness : evalVerdict 21 21 1 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness : evalVerdict 4 4 1 = StatutoryVerdict.silent := by
  decide

theorem export_total_boundary_holds_witness :
    evalVerdict 100 101 7 = StatutoryVerdict.holds := by
  decide

theorem export_total_boundary_negated_witness :
    evalVerdict 100 101 5 = StatutoryVerdict.negated := by
  decide

end NormVM.Clusters.BetrvgS9Betriebsratsgroesse.Export
