import NormVM.DeonticCore

-- Public verified interface for the EStG § 15b Abs. 3 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS15b.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s15b"
def statutoryCitation : String := "EStG § 15b Abs. 3"

/-- Verdict from the three § 15b Abs. 3 elements, in the same order as core.lean.
    The ratio is in basis points (1000 bps = 10 Prozent). -/
def evalVerdict (lossInTaxShelterModel withinInitialPhase : Bool)
    (lossToCapitalRatioBps : Int) : StatutoryVerdict :=
  if lossInTaxShelterModel then
    (if withinInitialPhase && decide (1000 < lossToCapitalRatioBps)
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true 1500 = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false 500 = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false 0 = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS15b.Export
