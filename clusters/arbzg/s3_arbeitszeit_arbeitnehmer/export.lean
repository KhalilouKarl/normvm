import NormVM.DeonticCore

-- Public verified interface for the ArbZG § 3 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ArbzgS3.Export

open NormVM.DeonticCore

def clusterId : String := "arbzg_s3_arbeitszeit_arbeitnehmer"
def statutoryCitation : String := "ArbZG § 3 Satz 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (arbeitszeitHundertstel : Int) (ausgleichSechsMonate : Bool) (ausgleich24Wochen : Bool) :
    StatutoryVerdict :=
  if decide (arbeitszeitHundertstel > 800) then
    (if (decide (arbeitszeitHundertstel ≤ 1000) && (ausgleichSechsMonate || ausgleich24Wochen)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict 1000 true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict 1001 true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict 0 true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ArbzgS3.Export
