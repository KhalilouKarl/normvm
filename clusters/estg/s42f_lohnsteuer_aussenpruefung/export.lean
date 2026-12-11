import NormVM.DeonticCore

-- Public verified interface for the EStG § 42f Abs. 2 Satz 2 und 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS42f.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s42f_lohnsteuer_aussenpruefung"
def statutoryCitation : String := "EStG § 42f Abs. 2 Satz 2 und 3"

/-- Verdict from the three § 42f Abs. 2 elements, in the same order as core.lean. -/
def evalVerdict (lohnsteuerAuditByAuthorisedPerson personIsOrDisputedEmployee
    requestedInfoConcernsIncome : Bool) : StatutoryVerdict :=
  if lohnsteuerAuditByAuthorisedPerson then
    (if personIsOrDisputedEmployee && requestedInfoConcernsIncome
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS42f.Export
