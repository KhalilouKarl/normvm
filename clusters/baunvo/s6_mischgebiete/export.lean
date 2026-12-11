import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 6 Absatz 2 Nummer 8 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS6.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s6_mischgebiete"
def statutoryCitation : String := "BauNVO § 6 Absatz 2 Nummer 8"

/-- Verdict from the three conditions, in the same order as core.lean. -/
def evalVerdict (entertainmentVenue inPartOfArea partPredominantlyCommercial : Bool) :
    StatutoryVerdict :=
  if entertainmentVenue then
    (if inPartOfArea && partPredominantlyCommercial
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS6.Export
