import NormVM.DeonticCore

-- Public verified interface for the EStG § 7i Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS7i.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s7i_erhoehte_absetzungen_baudenkmalen"
def statutoryCitation : String := "EStG § 7i"

/-- Verdict from the three § 7i Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (baudenkmalInGermany worksForPreservationOrUsefulUse
    costsNotCoveredByPublicSubsidies : Bool) : StatutoryVerdict :=
  if baudenkmalInGermany then
    (if worksForPreservationOrUsefulUse && costsNotCoveredByPublicSubsidies
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS7i.Export
