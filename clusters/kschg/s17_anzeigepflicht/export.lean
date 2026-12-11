import NormVM.DeonticCore

-- Public verified interface for the KSchG § 17 Abs. 1 Anzeigepflicht cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KschgS17.Export

open NormVM.DeonticCore

def clusterId : String := "kschg_s17_anzeigepflicht"
def statutoryCitation : String := "KSchG § 17 Abs. 1"

/-- Size bands of § 17 Abs. 1 Nr. 1 to 3, same order and thresholds as core.lean. -/
def sizeBandsMet (regular dismissed : Int) : Bool :=
  (decide (regular > 20) && decide (regular < 60) && decide (dismissed > 5)) ||
  (decide (regular ≥ 60) && decide (regular < 500) &&
    (decide (dismissed * 100 ≥ regular * 10) || decide (dismissed > 25))) ||
  (decide (regular ≥ 500) && decide (dismissed ≥ 30))

/-- Verdict from the four § 17 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (employerDismissal : Bool) (windowDays regularStaff dismissedCount : Int) :
    StatutoryVerdict :=
  if employerDismissal then
    (if decide (windowDays ≤ 30) && sizeBandsMet regularStaff dismissedCount
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 30 21 6 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 31 21 6 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 30 21 6 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.KschgS17.Export
