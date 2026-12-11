import NormVM.DeonticCore

-- Public verified interface for the SGG § 109 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS109.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s109"
def statutoryCitation : String := "SGG § 109 Abs. 1 Satz 1"

/-- Verdict from the three § 109 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (aufAntrag antragstellerKreis antragBenenntArzt : Bool) : StatutoryVerdict :=
  if aufAntrag then
    (if antragstellerKreis && antragBenenntArzt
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

end NormVM.Clusters.SggS109.Export
