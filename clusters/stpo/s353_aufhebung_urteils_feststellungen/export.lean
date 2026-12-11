import NormVM.DeonticCore

-- Public verified interface for the StPO § 353 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS353.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s353_aufhebung_urteils_feststellungen"
def statutoryCitation : String := "StPO § 353 Abs. 2"

/-- Verdict from the three conditions, in the same order as core.lean. -/
def evalVerdict (underlyingFindings findingsAffected violationGroundsReversal : Bool) :
    StatutoryVerdict :=
  if underlyingFindings then
    (if findingsAffected && violationGroundsReversal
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

end NormVM.Clusters.StpoS353.Export
