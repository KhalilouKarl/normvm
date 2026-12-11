import NormVM.DeonticCore

-- Public verified interface for the AktG § 83 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.AktgS83.Export

open NormVM.DeonticCore

def clusterId : String := "aktg_s83_vorbereitung_ausfuehrung_hauptversammlungsbeschluessen"
def statutoryCitation : String := "AktG § 83 Abs. 1"

/-- Verdict from the three § 83 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (onHvDemand measureInHvCompetence contractRequiresHvConsent : Bool) : StatutoryVerdict :=
  if onHvDemand then
    (if measureInHvCompetence || contractRequiresHvConsent
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.AktgS83.Export
