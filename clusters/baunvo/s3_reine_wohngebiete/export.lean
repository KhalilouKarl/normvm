import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 3 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS3.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s3_reine_wohngebiete"
def statutoryCitation : String := "BauNVO § 3 Abs. 2"

/-- Verdict from the four § 3 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (reineWohngebiet wohngebaeude kinderbetreuung dientBewohnern : Bool) :
    StatutoryVerdict :=
  if reineWohngebiet then
    (if wohngebaeude || (kinderbetreuung && dientBewohnern)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS3.Export
