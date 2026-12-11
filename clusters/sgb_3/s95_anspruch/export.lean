import NormVM.DeonticCore

-- Public verified interface for the SGB III § 95 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Sgb3S95.Export

open NormVM.DeonticCore

def clusterId : String := "sgb_3_s95_anspruch"
def statutoryCitation : String := "SGB III § 95 Satz 1"

/-- Verdict from the four SGB III § 95 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (erheblicherArbeitsausfall betrieblicheVoraussetzungen persoenlicheVoraussetzungen
    arbeitsausfallAngezeigt : Bool) : StatutoryVerdict :=
  if erheblicherArbeitsausfall then
    (if betrieblicheVoraussetzungen && persoenlicheVoraussetzungen && arbeitsausfallAngezeigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Sgb3S95.Export
