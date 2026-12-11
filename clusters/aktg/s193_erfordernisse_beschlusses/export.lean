import NormVM.DeonticCore

-- Public verified interface for the AktG § 193 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS193.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s193_erfordernisse_beschlusses"
def statutoryCitation : String := "AktG § 193 Abs. 1 Satz 1"

/-- Verdict from the two § 193 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (conditionalCapitalResolution : Bool) (representedCapitalBps : Int) :
    StatutoryVerdict :=
  if conditionalCapitalResolution then
    (if 7500 ≤ representedCapitalBps then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 7500 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 7499 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 7500 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS193.Export
