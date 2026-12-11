import NormVM.DeonticCore

-- Public verified interface for the MarkenG § 8 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.MarkengS8.Export

open NormVM.DeonticCore

def clusterId : String := "markeng_s8_absolute_schutzhindernisse"
def statutoryCitation : String := "MarkenG § 8 Abs. 1"

/-- Verdict from the three § 8 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (isProtectableSign authoritiesCannotDetermine publicCannotDetermine : Bool) :
    StatutoryVerdict :=
  if isProtectableSign then
    (if authoritiesCannotDetermine || publicCannotDetermine
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.MarkengS8.Export
