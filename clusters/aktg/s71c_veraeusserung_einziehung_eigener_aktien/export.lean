import NormVM.DeonticCore

-- Public verified interface for the AktG § 71c Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS71c.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s71c_abs2_satz1"
def statutoryCitation : String := "AktG § 71c Abs. 2 Satz 1"

/-- Verdict from the two § 71c Abs. 2 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (lawfullyAcquiredAndHeld : Bool) (heldShareBps : Int) : StatutoryVerdict :=
  if lawfullyAcquiredAndHeld then
    (if heldShareBps > 1000 then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 1001 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 1000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS71c.Export
