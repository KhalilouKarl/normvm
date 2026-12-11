import NormVM.DeonticCore

-- Public verified interface for the RVG § 15 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.RvgS15.Export

open NormVM.DeonticCore

def clusterId : String := "rvg_s15_abgeltungsbereich_gebuehren"
def statutoryCitation : String := "RVG § 15 Abs. 4"

/-- Verdict from the three § 15 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (feesAlreadyArisen earlyEndOrMandateEnd noContraryProvision : Bool) :
    StatutoryVerdict :=
  if feesAlreadyArisen then
    (if earlyEndOrMandateEnd && noContraryProvision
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

end NormVM.Clusters.RvgS15.Export
