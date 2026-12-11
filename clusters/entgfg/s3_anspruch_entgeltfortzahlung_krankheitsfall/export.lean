import NormVM.DeonticCore

-- Public verified interface for the EntgFG § 3 Abs. 1 Satz 1 und 2, Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EntgfgS3.Export

open NormVM.DeonticCore

def clusterId : String := "entgfg_s3_anspruch_entgeltfortzahlung_krankheitsfall"
def statutoryCitation : String := "EntgFG § 3 Abs. 1 Satz 1 und 2, Abs. 3"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (verhindertKrankheit : Bool) (verschulden : Bool) (dauerTage : Int) (fortsetzungserkrankungAusgeschoepft : Bool) (sechsMonateFrei : Bool) (zwoelfMonateAbgelaufen : Bool) :
    StatutoryVerdict :=
  if verhindertKrankheit then
    (if (!(verschulden) && decide (dauerTage ≥ 28) && (!(fortsetzungserkrankungAusgeschoepft) || sechsMonateFrei || zwoelfMonateAbgelaufen)) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false 28 true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true 28 true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 28 false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EntgfgS3.Export
