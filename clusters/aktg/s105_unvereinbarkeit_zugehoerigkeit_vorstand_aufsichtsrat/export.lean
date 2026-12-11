import NormVM.DeonticCore

-- Public verified interface for the AktG § 105 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS105.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s105_unvereinbarkeit_zugehoerigkeit_vorstand_aufsichtsrat"
def statutoryCitation : String := "AktG § 105 Abs. 1"

/-- Verdict from the five § 105 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (supervisoryBoardMember alsoManagementBoardMember permanentDeputyOfManagementBoard
    procurationHolder generalCommercialAgent : Bool) : StatutoryVerdict :=
  if supervisoryBoardMember then
    (if alsoManagementBoardMember || permanentDeputyOfManagementBoard
        || procurationHolder || generalCommercialAgent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS105.Export
