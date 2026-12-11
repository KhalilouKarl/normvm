import NormVM.DeonticCore

-- Public verified interface for the StBerG § 28a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StbergS28a.Export

open NormVM.DeonticCore

def clusterId : String := "stberg_s28a_befugnisse_aufsichtsbehoerde"
def statutoryCitation : String := "StBerG § 28a Abs. 2"

/-- Verdict from the three § 28a Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (pruefungBetroffen aufVerlangen erforderlichZurDurchfuehrung : Bool) :
    StatutoryVerdict :=
  if pruefungBetroffen then
    (if aufVerlangen && erforderlichZurDurchfuehrung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StbergS28a.Export
