import NormVM.DeonticCore

-- Public verified interface for the ZPO § 581 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS581.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s581_besondere_voraussetzungen_restitutionsklage"
def statutoryCitation : String := "ZPO § 581 Abs. 1"

/-- Verdict from the three § 581 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (restitutionsgrundNr1Bis5 verurteilungWegenStraftat strafverfahrenNichtMoeglich : Bool) :
    StatutoryVerdict :=
  if restitutionsgrundNr1Bis5 then
    (if verurteilungWegenStraftat || strafverfahrenNichtMoeglich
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

end NormVM.Clusters.ZpoS581.Export
