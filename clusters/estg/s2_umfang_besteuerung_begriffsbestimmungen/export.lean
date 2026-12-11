import NormVM.DeonticCore

-- Public verified interface for the EStG § 2 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS2.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s2_umfang_besteuerung_begriffsbestimmungen"
def statutoryCitation : String := "EStG § 2 Abs. 1 Satz 1"

/-- Verdict from the three elements, in the same order as the manifest. -/
def evalVerdict (listedIncomeKind realisedUnbeschraenkt inlaendischBeschraenkt : Bool) :
    StatutoryVerdict :=
  if listedIncomeKind then
    (if realisedUnbeschraenkt || inlaendischBeschraenkt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS2.Export
