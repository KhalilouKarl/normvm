import NormVM.DeonticCore

-- Public verified interface for the BGB § 307 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS307.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s307_inhaltskontrolle"
def statutoryCitation : String := "BGB § 307 Abs. 1"

/-- Verdict from the three § 307 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (agbClause unangemessenTreuGlauben nichtKlarVerstaendlich : Bool) :
    StatutoryVerdict :=
  if agbClause then
    (if unangemessenTreuGlauben || nichtKlarVerstaendlich
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS307.Export
