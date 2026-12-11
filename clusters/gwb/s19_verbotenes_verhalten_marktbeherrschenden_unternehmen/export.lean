import NormVM.DeonticCore

-- Public verified interface for the GWB § 19 Abs. 2 Nr. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.GwbS19.Export

open NormVM.DeonticCore

def clusterId : String := "gwb_s19_verbotenes_verhalten_marktbeherrschenden_unternehmen"
def statutoryCitation : String := "GWB § 19 Abs. 2 Nr. 3"

/-- Verdict from the four elements, in the same order as core.lean. -/
def evalVerdict (marktbeherrschend vergleichsentgelteBestehen ungunstigerGefordert sachlichGerechtfertigt : Bool) :
    StatutoryVerdict :=
  if marktbeherrschend then
    (if vergleichsentgelteBestehen && ungunstigerGefordert && !sachlichGerechtfertigt
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.GwbS19.Export
