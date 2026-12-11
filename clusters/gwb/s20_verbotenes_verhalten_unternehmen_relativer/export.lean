import NormVM.DeonticCore

-- Public verified interface for the GWB § 20 Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GwbS20.Export

open NormVM.DeonticCore

def clusterId : String := "gwb_s20_verbotenes_verhalten_unternehmen_relativer"
def statutoryCitation : String := "GWB § 20 Abs. 3 Satz 1"

/-- Verdict from the four § 20 Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (superiorMarketPower marketPowerExploited competitorHindered hindranceUnbillig : Bool) :
    StatutoryVerdict :=
  if superiorMarketPower then
    (if marketPowerExploited && competitorHindered && hindranceUnbillig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GwbS20.Export
