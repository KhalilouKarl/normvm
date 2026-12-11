import NormVM.DeonticCore

-- Public verified interface for the ZPO § 30a cluster (Gerichtsstand bei Bergungsansprüchen).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.ZpoS30a.Export

open NormVM.DeonticCore

def clusterId : String := "zpo_s30a_gerichtsstand_bergungsanspruechen"
def statutoryCitation : String := "ZPO § 30a"

/-- Verdict from the three § 30a elements, in the same order as core.lean. -/
def evalVerdict (salvage_claim defendant_lacks_domestic_forum plaintiff_has_domestic_general_forum : Bool) :
    StatutoryVerdict :=
  if salvage_claim then
    (if defendant_lacks_domestic_forum && plaintiff_has_domestic_general_forum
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

end NormVM.Clusters.ZpoS30a.Export
