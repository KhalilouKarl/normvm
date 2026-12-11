import NormVM.DeonticCore

-- Public verified interface for the GewO § 35 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GewoS35.Export

open NormVM.DeonticCore

def clusterId : String := "gewo_s35_gewerbeuntersagung_wegen_unzuverlaessigkeit"
def statutoryCitation : String := "GewO § 35 Abs. 1 Satz 1"

/-- Verdict from the three § 35 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (tatsachenVorliegen unzuverlaessigkeitDartun erforderlichSchutz : Bool) :
    StatutoryVerdict :=
  if tatsachenVorliegen then
    (if unzuverlaessigkeitDartun && erforderlichSchutz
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

end NormVM.Clusters.GewoS35.Export
