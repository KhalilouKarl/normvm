import NormVM.DeonticCore

-- Public verified interface for the ZPO § 335 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS335.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s335_unzulaessigkeit_einer_versaeumnisentscheidung"
def statutoryCitation : String := "ZPO § 335 Abs. 1"

/-- Verdict from the six § 335 Abs. 1 elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (antragGestellt nachweisNichtBeschaffbar nichtOrdnungsgemaessGeladen
    vorbringenOderAntragVerspaetet fristOderBelehrung331_3Fehlt zurueckweisung79_3Verspaetet : Bool) :
    StatutoryVerdict :=
  if antragGestellt then
    (if nachweisNichtBeschaffbar || nichtOrdnungsgemaessGeladen || vorbringenOderAntragVerspaetet
        || fristOderBelehrung331_3Fehlt || zurueckweisung79_3Verspaetet
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS335.Export
