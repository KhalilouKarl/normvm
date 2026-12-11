import NormVM.DeonticCore

-- Public verified interface for the EStG § 42g Abs. 3 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS42g.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s42g_lohnsteuer_nachschau"
def statutoryCitation : String := "EStG § 42g Abs. 3 Satz 1"

/-- Verdict from the three § 42g Abs. 3 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (on_demand_by_auditor requested_items_concern_nachschau_facts
    zweckdienlich_for_steuerliche_erheblichkeit : Bool) : StatutoryVerdict :=
  if on_demand_by_auditor then
    (if requested_items_concern_nachschau_facts && zweckdienlich_for_steuerliche_erheblichkeit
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

end NormVM.Clusters.EstgS42g.Export
