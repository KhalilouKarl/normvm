import NormVM.DeonticCore

-- Public verified interface for the KStG § 23 Abs. 1 Körperschaftsteuer cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.KstgS23Koerperschaftsteuer.Export

open NormVM.DeonticCore

def clusterId : String := "kstg_1977_s23_koerperschaftsteuer"
def statutoryCitation : String := "KStG § 23 Abs. 1 Nr. 1 bis 6"

/-- Statutory rate in percent for a Veranlagungszeitraum, same table as core.lean. -/
def statutoryRatePercent (year : Int) : Int :=
  if year ≤ 2027 then 15
  else if year = 2028 then 14
  else if year = 2029 then 13
  else if year = 2030 then 12
  else if year = 2031 then 11
  else 10

/-- Verdict from the scope flag, the assessment year and the claimed rate, in the same order as core.lean. -/
def evalVerdict (isKoerperschaft : Bool) (assessmentYear claimedRatePercent : Int) : StatutoryVerdict :=
  if isKoerperschaft then
    (if decide (claimedRatePercent = statutoryRatePercent assessmentYear)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 2027 15 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 2028 15 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 2027 15 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.KstgS23Koerperschaftsteuer.Export
