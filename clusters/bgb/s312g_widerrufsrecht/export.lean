import NormVM.DeonticCore

-- Public verified interface for the BGB § 312g Abs. 1 Widerrufsrecht cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BgbS312gWiderrufsrecht.Export

open NormVM.DeonticCore

def clusterId : String := "bgb_s312g_widerrufsrecht"
def statutoryCitation : String := "BGB § 312g Abs. 1"

/-- Verdict from the three § 312g Abs. 1 inputs, in the same order as core.lean. -/
def evalVerdict (consumerParty outsideBusinessPremises distanceContract : Bool) :
    StatutoryVerdict :=
  if outsideBusinessPremises || distanceContract then
    (if consumerParty then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict false true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BgbS312gWiderrufsrecht.Export
