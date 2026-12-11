import NormVM.DeonticCore

-- Public verified interface for the StBerG § 55 Abs. 3 Satz 1 Nr. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS55.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s55_erloeschen_ruecknahme_widerruf_anerkennung"
def statutoryCitation : String := "StBerG § 55 Abs. 3 Satz 1 Nr. 2"

/-- Verdict from the three § 55 Abs. 3 Satz 1 Nr. 2 elements, in the same order as core.lean. -/
def evalVerdict (recognitionInForce vermoegensverfall clientsInterestsNotEndangered : Bool) :
    StatutoryVerdict :=
  if recognitionInForce then
    (if vermoegensverfall && !clientsInterestsNotEndangered
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS55.Export
