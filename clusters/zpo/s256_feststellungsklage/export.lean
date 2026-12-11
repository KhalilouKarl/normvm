import NormVM.DeonticCore

-- Public verified interface for the ZPO § 256 Abs. 1 Feststellungsklage cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS256.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s256_feststellungsklage"
def statutoryCitation : String := "ZPO § 256 Abs. 1"

/-- Verdict from the two § 256 Abs. 1 elements, in the same order as the manifest. -/
def evalVerdict (claimOnRelationOrDocument plaintiffLegalInterest : Bool) : StatutoryVerdict :=
  if claimOnRelationOrDocument then
    (if plaintiffLegalInterest then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS256.Export
