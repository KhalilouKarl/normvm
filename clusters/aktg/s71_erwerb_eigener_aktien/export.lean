import NormVM.DeonticCore

-- Public verified interface for the AktG § 71 Abs. 1 Nr. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS71.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s71_erwerb_eigener_aktien"
def statutoryCitation : String := "AktG § 71 Abs. 1 Nr. 1, Abs. 2"

/-- Verdict from the five elements, in the element order of manifest.json:
    company_acquires_own_shares, averts_severe_imminent_damage, aggregate_share_bps,
    reserve_could_be_formed, issue_amount_fully_paid. -/
def evalVerdict (companyAcquiresOwnShares averts : Bool) (aggregateShareBps : Int)
    (reserveCouldBeFormed issueAmountFullyPaid : Bool) : StatutoryVerdict :=
  if companyAcquiresOwnShares then
    (if averts && reserveCouldBeFormed && issueAmountFullyPaid
        && decide (aggregateShareBps ≤ 1000)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 1000 true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 2000 false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 0 false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS71.Export
