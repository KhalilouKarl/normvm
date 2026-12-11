import NormVM.DeonticCore

-- Public verified interface for the BBesG § 12 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BbesgS12.Export

open NormVM.DeonticCore

def clusterId : String := "bbesg_s12_rueckforderung_bezuegen"
def statutoryCitation : String := "BBesG § 12 Abs. 1"

/-- Verdict from the four § 12 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (personalStatus statutoryPayChange retroactive worseOff : Bool) :
    StatutoryVerdict :=
  if statutoryPayChange then
    (if personalStatus && retroactive && worseOff
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BbesgS12.Export
