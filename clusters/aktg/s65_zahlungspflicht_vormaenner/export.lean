import NormVM.DeonticCore

-- Public verified interface for the AktG § 65 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS65.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s65_zahlungspflicht_vormaenner"
def statutoryCitation : String := "AktG § 65 Abs. 1"

/-- Verdict from the three § 65 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (registered_prior_holder not_recoverable_from_successors
    presumption_non_receipt_applies : Bool) : StatutoryVerdict :=
  if registered_prior_holder then
    (if not_recoverable_from_successors || presumption_non_receipt_applies
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS65.Export
