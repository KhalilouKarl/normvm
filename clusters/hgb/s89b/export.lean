import NormVM.DeonticCore

-- Public verified interface for the HGB § 89b Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.HgbS89b.Export

open NormVM.DeonticCore

def clusterId : String := "hgb_s89b"
def statutoryCitation : String := "HGB § 89b Abs. 1 Satz 1 Nr. 1 und 2, Satz 2"

/-- Verdict from the four § 89b Abs. 1 conditions, in the same order as core.lean. -/
def evalVerdict (contractEnded customerWonByAgent principalBenefit paymentEquitable : Bool) :
    StatutoryVerdict :=
  if contractEnded then
    (if customerWonByAgent && principalBenefit && paymentEquitable
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.HgbS89b.Export
