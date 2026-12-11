import NormVM.DeonticCore

-- Public verified interface for the ZPO § 543 Abs. 1 admission cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS543.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s543_zulassungsrevision"
def statutoryCitation : String := "ZPO § 543 Abs. 1"

/-- Verdict from the three § 543 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (revisionInQuestion berufungsgerichtZugelassen revisionsgerichtZugelassen : Bool) :
    StatutoryVerdict :=
  if revisionInQuestion then
    (if berufungsgerichtZugelassen || revisionsgerichtZugelassen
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

end NormVM.Clusters.ZpoS543.Export
