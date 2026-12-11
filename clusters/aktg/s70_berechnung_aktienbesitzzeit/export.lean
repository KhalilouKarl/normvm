import NormVM.DeonticCore

-- Public verified interface for the AktG § 70 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS70.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s70_berechnung_aktienbesitzzeit"
def statutoryCitation : String := "AktG § 70 Satz 1"

/-- Verdict from the three AktG § 70 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (holdingPeriodRequired transferClaimHeld obligorListedInstitution : Bool) :
    StatutoryVerdict :=
  if holdingPeriodRequired then
    (if transferClaimHeld && obligorListedInstitution
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS70.Export
