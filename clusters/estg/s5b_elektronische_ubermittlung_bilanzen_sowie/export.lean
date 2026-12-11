import NormVM.DeonticCore

-- Public verified interface for the EStG § 5b Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS5b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s5b_elektronische_ubermittlung_bilanzen_sowie"
def statutoryCitation : String := "EStG § 5b Abs. 2"

/-- Verdict from the three § 5b Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (profit_determined_4_1_5_5a request_filed hardship_avoidance : Bool) :
    StatutoryVerdict :=
  if profit_determined_4_1_5_5a then
    (if request_filed && hardship_avoidance then StatutoryVerdict.holds
     else StatutoryVerdict.negated)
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

end NormVM.Clusters.EstgS5b.Export
