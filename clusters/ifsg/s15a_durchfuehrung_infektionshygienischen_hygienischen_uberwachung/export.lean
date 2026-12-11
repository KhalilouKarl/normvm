import NormVM.DeonticCore

-- Public verified interface for the IfSG § 15a Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS15a.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s15a_durchfuehrung_infektionshygienischen_hygienischen_uberwachung"
def statutoryCitation : String := "IfSG § 15a Abs. 2"

/-- Verdict from the four § 15a Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (monitoringAbs1Type personHoldsRelevantFacts informationDemanded
    exposesToProsecution : Bool) : StatutoryVerdict :=
  if monitoringAbs1Type then
    (if personHoldsRelevantFacts && informationDemanded && !exposesToProsecution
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

end NormVM.Clusters.IfsgS15a.Export
