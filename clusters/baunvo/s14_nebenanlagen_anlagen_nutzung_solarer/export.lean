import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 14 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS14.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s14_nebenanlagen_anlagen_nutzung_solarer"
def statutoryCitation : String := "BauNVO § 14 Abs. 3 Satz 1"

/-- Verdict from the four § 14 Abs. 3 Satz 1 elements, in the same order as manifest.json. -/
def evalVerdict (solarUntergeordnet lageDachAussenwandOderKwk nichtNach2bis13Zulaessig
    einspeisungVollstOderUeberwiegend : Bool) : StatutoryVerdict :=
  if solarUntergeordnet then
    (if lageDachAussenwandOderKwk && nichtNach2bis13Zulaessig && einspeisungVollstOderUeberwiegend
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS14.Export
