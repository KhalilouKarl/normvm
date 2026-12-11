import NormVM.DeonticCore

-- Public verified interface for the VwGO § 23 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS23.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s23"
def statutoryCitation : String := "VwGO § 23 Abs. 1"

/-- Verdict from the six § 23 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (berufungZumAmt clergyOrHonoraryJudge twoTermsServed medicalProfession
    pharmacyHeadAlone retirementAgeReached : Bool) : StatutoryVerdict :=
  if berufungZumAmt then
    (if clergyOrHonoraryJudge || twoTermsServed || medicalProfession || pharmacyHeadAlone
        || retirementAgeReached
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS23.Export
