import NormVM.DeonticCore

-- Public verified interface for the BUrlG § 7 Abs. 2 Satz 2 cluster (Teilung des Urlaubs).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BurlgS7.Export

open NormVM.DeonticCore

def clusterId : String := "burlg_s7_zeitpunkt_ubertragbarkeit_abgeltung_urlaubs"
def statutoryCitation : String := "BUrlG § 7 Abs. 2 Satz 2"

/-- Verdict from the three § 7 Abs. 2 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (notContinuousForReasons urgentReasons : Bool) (entitlementWorkdays : Int) :
    StatutoryVerdict :=
  if notContinuousForReasons then
    (if urgentReasons && decide (12 < entitlementWorkdays)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 13 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 13 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true 13 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BurlgS7.Export
