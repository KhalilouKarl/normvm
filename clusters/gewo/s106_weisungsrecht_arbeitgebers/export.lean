import NormVM.DeonticCore

-- Public verified interface for the GewO § 106 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GewoS106.Export

open NormVM.DeonticCore

def clusterId : String := "gewo_s106_weisungsrecht_arbeitgebers"
def statutoryCitation : String := "GewO § 106 Satz 1"

/-- Verdict from the four conditions, in the same order as core.lean and manifest.json. -/
def evalVerdict (bestimmungInhaltOrtZeit nichtImArbeitsvertrag nichtInBvTvOderGesetz nachBilligemErmessen : Bool) :
    StatutoryVerdict :=
  if bestimmungInhaltOrtZeit then
    (if nichtImArbeitsvertrag && nichtInBvTvOderGesetz && nachBilligemErmessen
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

end NormVM.Clusters.GewoS106.Export
