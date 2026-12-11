import NormVM.DeonticCore

-- Public verified interface for the EStG § 45d Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS45d.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s45d_mitteilungen_an_bundeszentralamt_steuern"
def statutoryCitation : String := "EStG § 45d Abs. 1 Satz 1"

/-- Verdict from the four § 45d Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (withholdingObligor freistellungsauftragErteilt freistellungOutcomeOrRequest
    nichtveranlagungBescheinigung : Bool) : StatutoryVerdict :=
  if withholdingObligor then
    (if (freistellungsauftragErteilt && freistellungOutcomeOrRequest)
        || nichtveranlagungBescheinigung
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS45d.Export
