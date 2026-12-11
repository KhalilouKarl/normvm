import NormVM.DeonticCore

-- Public verified interface for the GWB § 107 Abs. 1 Nr. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GwbS107.Export

open NormVM.DeonticCore

def clusterId : String := "gwb_s107_allgemeine_ausnahmen"
def statutoryCitation : String := "GWB § 107 Abs. 1 Nr. 4"

/-- Verdict from the five elements, in the same order as the manifest elements. -/
def evalVerdict (publicContractOrConcession civilProtectionService nonprofitProvider cpvListed
    ambulancePatientTransport : Bool) : StatutoryVerdict :=
  if publicContractOrConcession then
    (if civilProtectionService && nonprofitProvider && cpvListed && !ambulancePatientTransport
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GwbS107.Export
