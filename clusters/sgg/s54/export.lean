import NormVM.DeonticCore

-- Public verified interface for the SGG § 54 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS54.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s54"
def statutoryCitation : String := "SGG § 54 Abs. 1 Satz 1 und 2"

/-- Verdict from the three § 54 Abs. 1 conditions, in the same order as core.lean. -/
def evalVerdict (klagebegehren keineAnderslautendeGesetzlicheBestimmung behauptetBeschwert : Bool) :
    StatutoryVerdict :=
  if klagebegehren then
    (if keineAnderslautendeGesetzlicheBestimmung && behauptetBeschwert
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

end NormVM.Clusters.SggS54.Export
