import NormVM.DeonticCore

-- Public verified interface for the GWB § 35 Zusammenschlusskontrolle cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GwbS35Fusionskontrolle.Export

open NormVM.DeonticCore

def clusterId : String := "gwb_s35_fusionskontrolle"
def statutoryCitation : String := "GWB § 35 Abs. 1 Nr. 1 und Nr. 2"

/-- Verdict from the gate and the three amounts in EUR cents, in the same order as core.lean. -/
def evalVerdict (zusammenschlussPresent : Bool) (worldwideTurnoverCents domesticTurnoverACents
    domesticTurnoverBCents : Int) : StatutoryVerdict :=
  if zusammenschlussPresent then
    (if decide (50000000000 < worldwideTurnoverCents) &&
        ((decide (5000000000 < domesticTurnoverACents) && decide (1750000000 < domesticTurnoverBCents)) ||
         (decide (5000000000 < domesticTurnoverBCents) && decide (1750000000 < domesticTurnoverACents)))
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else
    StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 60000000000 6000000000 2000000000 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 60000000000 6000000000 1000000000 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 60000000000 6000000000 2000000000 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GwbS35Fusionskontrolle.Export
