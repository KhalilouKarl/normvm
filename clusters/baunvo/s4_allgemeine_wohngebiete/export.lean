import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 4 Abs. 2 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS4.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s4_allgemeine_wohngebiete"
def statutoryCitation : String := "BauNVO § 4 Abs. 2 Nr. 2"

/-- Verdict from the three elements, in the same order as manifest.tatbestand. -/
def evalVerdict (inAllgemeinesWohngebiet dientVersorgungDesGebiets
    ladenSchankSpeiseOderNichtStoerenderHandwerk : Bool) : StatutoryVerdict :=
  if inAllgemeinesWohngebiet then
    (if dientVersorgungDesGebiets && ladenSchankSpeiseOderNichtStoerenderHandwerk
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS4.Export
