import NormVM.DeonticCore

-- Public verified interface for the GewStG § 11 Abs. 1 Satz 3 Kürzung cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GewstgS11Steuermesszahl.Export

open NormVM.DeonticCore

def clusterId : String := "gewstg_s11_steuermesszahl"
def statutoryCitation : String := "GewStG § 11 Abs. 1 Satz 3 Nr. 1 und 2"

/-- Verdict from the scope flags, the two group flags and the amounts (EUR cents), in the same order as core.lean. -/
def evalVerdict (tradeTaxEngaged naturalPersonOrPartnership nr2Undertaking : Bool)
    (gewerbeertragCents claimedDeductionCents : Int) : StatutoryVerdict :=
  let rounded := (gewerbeertragCents / 10000) * 10000
  let freibetrag : Int := if naturalPersonOrPartnership then 2450000 else 500000
  let statutory : Int := if decide (rounded ≤ freibetrag) then rounded else freibetrag
  if tradeTaxEngaged && (naturalPersonOrPartnership != nr2Undertaking) then
    (if decide (claimedDeductionCents = statutory) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false 3000000 2450000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false 3000000 0 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false 3000000 2450000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GewstgS11Steuermesszahl.Export
