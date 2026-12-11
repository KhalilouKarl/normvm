import NormVM.DeonticCore

-- Public verified interface for the EStG § 48b Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS48b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s48b_freistellungsbescheinigung"
def statutoryCitation : String := "EStG § 48b Abs. 1 Satz 1"

/-- Verdict from the three § 48b Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (application_filed claim_not_endangered domestic_agent_appointed : Bool) :
    StatutoryVerdict :=
  if application_filed then
    (if claim_not_endangered && domestic_agent_appointed
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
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

end NormVM.Clusters.EstgS48b.Export
