import NormVM.DeonticCore

-- Public verified interface for the BVFG § 15 Abs. 4 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BvfgS15.Export

open NormVM.DeonticCore

def clusterId : String := "bvfg_s15_bescheinigungen"
def statutoryCitation : String := "BVFG § 15 Abs. 4 Satz 1 und 2"

/-- Verdict from the three elements, in the same order as manifest.tatbestand.elements. -/
def evalVerdict (bescheinigungVorliegt erwirktDurchTauschungOderAngaben innerhalbFuenfJahreFrist : Bool) :
    StatutoryVerdict :=
  if bescheinigungVorliegt then
    (if erwirktDurchTauschungOderAngaben && innerhalbFuenfJahreFrist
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

end NormVM.Clusters.BvfgS15.Export
