import NormVM.DeonticCore

-- Public verified interface for the IfSG § 50 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS50.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s50_veraenderungsanzeige"
def statutoryCitation : String := "IfSG § 50"

/-- Verdict from the three § 50 elements, in the same order as core.lean. -/
def evalVerdict (activityS44 reportableEvent actingUnderS46 : Bool) : StatutoryVerdict :=
  if activityS44 then
    (if reportableEvent && !actingUnderS46
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS50.Export
