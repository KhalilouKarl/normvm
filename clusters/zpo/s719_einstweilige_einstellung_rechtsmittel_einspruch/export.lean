import NormVM.DeonticCore

-- Public verified interface for the ZPO § 719 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS719.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s719_einstweilige_einstellung_rechtsmittel_einspruch"
def statutoryCitation : String := "ZPO § 719 Abs. 2"

/-- Verdict from the four § 719 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (revisionFiled applicationMade irreparableDisadvantage overridingCreditorInterest : Bool) :
    StatutoryVerdict :=
  if revisionFiled then
    (if applicationMade && irreparableDisadvantage && !overridingCreditorInterest
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS719.Export
