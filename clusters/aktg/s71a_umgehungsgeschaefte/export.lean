import NormVM.DeonticCore

-- Public verified interface for the AktG § 71a Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS71a.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s71a_umgehungsgeschaefte"
def statutoryCitation : String := "AktG § 71a Abs. 1"

/-- Verdict from the five § 71a Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (loanOrSecurityByCompany purposeAcquireCompanyShares
    controlOrProfitTransferAgreement exceptionPrivilegedBusinessOrEmployee
    reserveNotFormableWithoutCapitalReduction : Bool) : StatutoryVerdict :=
  if loanOrSecurityByCompany then
    (if purposeAcquireCompanyShares && !controlOrProfitTransferAgreement
        && (!exceptionPrivilegedBusinessOrEmployee || reserveNotFormableWithoutCapitalReduction)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS71a.Export
