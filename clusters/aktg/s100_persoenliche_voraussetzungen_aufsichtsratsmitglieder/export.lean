import NormVM.DeonticCore

-- Public verified interface for the AktG § 100 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS100.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s100_persoenliche_voraussetzungen_aufsichtsratsmitglieder"
def statutoryCitation : String := "AktG § 100 Abs. 2 Satz 1"

/-- Verdict from the six § 100 Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (aufsichtsratCandidate tenSupervisoryBoards dependentCompanyLegalRepresentative
    capitalCompanyRepWithManagementOnBoard formerManagementListedCompanyTwoYears
    electedOnProposalOver25Percent : Bool) : StatutoryVerdict :=
  if aufsichtsratCandidate then
    (if tenSupervisoryBoards || dependentCompanyLegalRepresentative
        || capitalCompanyRepWithManagementOnBoard
        || (formerManagementListedCompanyTwoYears && !electedOnProposalOver25Percent)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS100.Export
