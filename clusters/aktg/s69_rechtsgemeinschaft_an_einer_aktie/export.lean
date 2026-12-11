import NormVM.DeonticCore

-- Public verified interface for the AktG § 69 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS69.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s69"
def statutoryCitation : String := "AktG § 69 Abs. 3 Satz 1"

/-- Verdict from the three § 69 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (companyDeclarationToShareholder sharedEntitlement noCommonRepresentativeNamed : Bool) :
    StatutoryVerdict :=
  if companyDeclarationToShareholder then
    (if sharedEntitlement && noCommonRepresentativeNamed then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS69.Export
