import NormVM.DeonticCore

-- Public verified interface for the AktG § 115 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS115.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s115"
def statutoryCitation : String := "AktG § 115 Abs. 1"

/-- Verdict from the six § 115 Abs. 1 elements, in the same order as core.lean and manifest.json. -/
def evalVerdict (creditToBoardMember supervisoryBoardConsent consentSpecificCredit
    consentMaxThreeMonthsAhead interestRepaymentResolved einzelkaufmannGoodsException : Bool) :
    StatutoryVerdict :=
  if creditToBoardMember then
    (if einzelkaufmannGoodsException
        || (supervisoryBoardConsent && consentSpecificCredit
            && consentMaxThreeMonthsAhead && interestRepaymentResolved)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS115.Export
