import NormVM.DeonticCore

-- Public verified interface for the EStG § 11b Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS11b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s11b_sonderbehandlung_erhaltungsaufwand_baudenkmalen"
def statutoryCitation : String := "EStG § 11b Abs. 1 Satz 1"

/-- Verdict from the four § 11b Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (baudenkmalImInland uncoveredByPublicSubsidies necessaryForPreservation
    coordinatedWithAuthority : Bool) : StatutoryVerdict :=
  if baudenkmalImInland then
    (if uncoveredByPublicSubsidies && necessaryForPreservation && coordinatedWithAuthority
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS11b.Export
