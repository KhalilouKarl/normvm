import NormVM.DeonticCore

-- Public verified interface for the IfSG § 52 Satz 1 and 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.IfsgS52.Export

open NormVM.DeonticCore

def clusterId : String := "ifsg_s52_abgabe"
def statutoryCitation : String := "IfSG § 52"

/-- Verdict from the three § 52 elements, in the same order as core.lean. -/
def evalVerdict (pathogenTransfer recipientStateFacility recipientAuthorized : Bool) :
    StatutoryVerdict :=
  if pathogenTransfer && !recipientStateFacility then
    (if recipientAuthorized then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.IfsgS52.Export
