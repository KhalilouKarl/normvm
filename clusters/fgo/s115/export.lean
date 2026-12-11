import NormVM.DeonticCore

-- Public verified interface for the FGO § 115 Abs. 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.FgoS115.Export

open NormVM.DeonticCore

def clusterId : String := "fgo_s115"
def statutoryCitation : String := "FGO § 115 Abs. 2"

/-- Verdict from the four elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (revisionZulassungsfrage grundsaetzlicheBedeutung fortbildungOderEinheitlichkeit verfahrensmangel : Bool) :
    StatutoryVerdict :=
  if revisionZulassungsfrage then
    (if grundsaetzlicheBedeutung || fortbildungOderEinheitlichkeit || verfahrensmangel
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.FgoS115.Export
