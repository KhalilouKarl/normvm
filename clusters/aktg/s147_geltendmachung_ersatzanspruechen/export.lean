import NormVM.DeonticCore

-- Public verified interface for the AktG § 147 Abs. 2 Satz 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS147.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s147_geltendmachung_ersatzanspruechen"
def statutoryCitation : String := "AktG § 147 Abs. 2 Satz 2"

/-- Verdict from the four § 147 Abs. 2 Satz 2 elements, in the same order as core.lean.
    The threshold is one tenth of the share capital (1000 basis points) or one million euro
    (100000000 cents) of nominal amount. -/
def evalVerdict (applicationByShareholders : Bool) (shareholdingBps shareholdingNominalCents : Int)
    (appointmentExpedient : Bool) : StatutoryVerdict :=
  if applicationByShareholders then
    (if decide (shareholdingBps ≥ 1000) || decide (shareholdingNominalCents ≥ 100000000) then
       (if appointmentExpedient then StatutoryVerdict.holds else StatutoryVerdict.negated)
     else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 1000 0 true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 1000 0 false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 0 0 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS147.Export
