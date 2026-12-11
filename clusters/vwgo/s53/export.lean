import NormVM.DeonticCore

-- Public verified interface for the VwGO § 53 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS53.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s53"
def statutoryCitation : String := "VwGO § 53 Abs. 1"

/-- Verdict from the six § 53 Abs. 1 elements, in the same order as core.lean. -/
def evalVerdict (rechtsstreitZustaendigkeitOffen gerichtVerhindert bezirksgrenzenUngewiss
    gerichtsstand52MehrereGerichte mehrereGerichteRechtskraeftigZustaendig
    mehrereGerichteRechtskraeftigUnzustaendig : Bool) : StatutoryVerdict :=
  if rechtsstreitZustaendigkeitOffen then
    (if gerichtVerhindert || bezirksgrenzenUngewiss || gerichtsstand52MehrereGerichte
        || mehrereGerichteRechtskraeftigZustaendig || mehrereGerichteRechtskraeftigUnzustaendig
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS53.Export
