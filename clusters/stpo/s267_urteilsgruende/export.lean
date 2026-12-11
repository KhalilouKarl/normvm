import NormVM.DeonticCore

-- Public verified interface for the StPO § 267 Abs. 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS267.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s267_urteilsgruende"
def statutoryCitation : String := "StPO § 267 Abs. 2 Satz 1"

/-- Verdict from the three § 267 Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (umstand_behauptet gesetzlich_besonders_vorgesehen wirkt_auf_strafbarkeit : Bool) :
    StatutoryVerdict :=
  if umstand_behauptet then
    (if gesetzlich_besonders_vorgesehen && wirkt_auf_strafbarkeit
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StpoS267.Export
