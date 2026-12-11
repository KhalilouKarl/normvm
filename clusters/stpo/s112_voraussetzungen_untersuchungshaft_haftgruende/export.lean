import NormVM.DeonticCore

-- Public verified interface for the StPO § 112 Abs. 1 pre-trial detention cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS112.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s112_voraussetzungen_untersuchungshaft_haftgruende"
def statutoryCitation : String := "StPO § 112 Abs. 1"

/-- Verdict from the four § 112 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (againstSuspect urgentSuspicion detentionGround disproportionate : Bool) :
    StatutoryVerdict :=
  if againstSuspect then
    (if urgentSuspicion && detentionGround && !disproportionate
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.StpoS112.Export
