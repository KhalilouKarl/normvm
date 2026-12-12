import NormVM.DeonticCore

-- Public verified interface for the SGG § 67 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS67.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s67"
def statutoryCitation : String := "SGG § 67 Abs. 1"

/-- Verdict from the three SGG § 67 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (fristVerhinderung ohneVerschulden aufAntrag : Bool) : StatutoryVerdict :=
  if fristVerhinderung then
    (if ohneVerschulden && aufAntrag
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

end NormVM.Clusters.SggS67.Export
