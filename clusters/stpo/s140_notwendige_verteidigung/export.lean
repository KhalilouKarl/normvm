import NormVM.DeonticCore

-- Public verified interface for the StPO § 140 Abs. 1 Nr. 11 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.StpoS140.Export

open NormVM.DeonticCore

def clusterId : String := "stpo_s140_notwendige_verteidigung"
def statutoryCitation : String := "StPO § 140 Abs. 1 Nr. 11"

/-- Verdict from the three elements, in the same order as the manifest. -/
def evalVerdict (beschuldigter sinnesbehindert bestellungBeantragt : Bool) : StatutoryVerdict :=
  if beschuldigter then
    (if sinnesbehindert && bestellungBeantragt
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

end NormVM.Clusters.StpoS140.Export
