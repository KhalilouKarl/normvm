import NormVM.DeonticCore

-- Public verified interface for the RVG § 14 Abs. 1 Satz 4-5 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.RvgS14.Export

open NormVM.DeonticCore

def clusterId : String := "rvg_s14_rahmengebuehren"
def statutoryCitation : String := "RVG § 14 Abs. 1 Satz 4 und 5"

/-- Verdict from the three § 14 elements, in the same order as core.lean. -/
def evalVerdict (thirdPartyReimbursable frameworkFee determinationUnreasonable : Bool) :
    StatutoryVerdict :=
  if thirdPartyReimbursable then
    (if frameworkFee && determinationUnreasonable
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

end NormVM.Clusters.RvgS14.Export
