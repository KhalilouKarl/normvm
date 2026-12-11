import NormVM.DeonticCore

-- Public verified interface for the ZPO § 571 Abs. 3 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS571.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s571_begruendung_praeklusion_ausnahmen_vom"
def statutoryCitation : String := "ZPO § 571 Abs. 3 Satz 2"

/-- Verdict from the three § 571 Abs. 3 Satz 2 elements, in the same order as core.lean. -/
def evalVerdict (notRaisedWithinDeadline admissionWouldNotDelay delaySufficientlyExcused : Bool) :
    StatutoryVerdict :=
  if notRaisedWithinDeadline then
    (if admissionWouldNotDelay || delaySufficientlyExcused
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.ZpoS571.Export
