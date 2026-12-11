import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 13a Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS13a.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s13a_ferienwohnungen"
def statutoryCitation : String := "BauNVO § 13a Satz 1"

/-- Verdict from the three BauNVO § 13a Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (wechselnderGaestekreis entgeltlichVoruebergehend eigeneHaeuslichkeit : Bool) :
    StatutoryVerdict :=
  if wechselnderGaestekreis then
    (if entgeltlichVoruebergehend && eigeneHaeuslichkeit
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

end NormVM.Clusters.BaunvoS13a.Export
