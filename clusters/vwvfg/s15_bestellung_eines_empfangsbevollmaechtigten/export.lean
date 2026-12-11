import NormVM.DeonticCore

-- Public verified interface for the VwVfG § 15 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwvfgS15.Export

open NormVM.DeonticCore

def clusterId : String := "vwvfg_s15_bestellung_eines_empfangsbevollmaechtigten"
def statutoryCitation : String := "VwVfG § 15"

/-- Verdict from the four § 15 elements, in the same order as core.lean. -/
def evalVerdict (foreignParty namedOnRequest agentNotNamed receiptDisproved : Bool) :
    StatutoryVerdict :=
  if foreignParty then
    (if namedOnRequest && agentNotNamed && !receiptDisproved
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwvfgS15.Export
