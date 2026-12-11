import NormVM.DeonticCore

-- Public verified interface for the GKG 2004 § 52 Abs. 5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Gkg2004S52.Export

open NormVM.DeonticCore

def clusterId : String := "gkg_2004_s52_verfahren_vor_gerichten_verwaltungs"
def statutoryCitation : String := "GKG 2004 § 52 Abs. 5"

/-- Verdict from the three § 52 Abs. 5 elements, in the same order as core.lean. -/
def evalVerdict (wertNichtFestgesetzt fgVerfahren wertNichtAusAkten : Bool) :
    StatutoryVerdict :=
  if wertNichtFestgesetzt then
    (if fgVerfahren && wertNichtAusAkten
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

end NormVM.Clusters.Gkg2004S52.Export
