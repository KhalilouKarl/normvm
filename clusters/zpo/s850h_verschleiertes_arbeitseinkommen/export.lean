import NormVM.DeonticCore

-- Public verified interface for the ZPO § 850h Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS850h.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s850h_verschleiertes_arbeitseinkommen"
def statutoryCitation : String := "ZPO § 850h Abs. 2 Satz 1"

/-- Verdict from the three § 850h Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (standingRelationship usuallyRemuneratedWork noOrDisproportionatelyLowPay : Bool) :
    StatutoryVerdict :=
  if standingRelationship then
    (if usuallyRemuneratedWork && noOrDisproportionatelyLowPay
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS850h.Export
