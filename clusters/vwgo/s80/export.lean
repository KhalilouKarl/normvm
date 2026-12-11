import NormVM.DeonticCore

-- Public verified interface for the VwGO § 80 Absatz 2 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS80.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s80"
def statutoryCitation : String := "VwGO § 80 Abs. 2 Satz 1"

/-- Verdict from the six elements, in the same order as the manifest elements. -/
def evalVerdict (rechtsbehelfErhoben abgabenOderKosten polizeiUnaufschiebbar
    gesetzlichVorgeschrieben verkehrswegeMobilfunkDritte sofortBesonders : Bool) :
    StatutoryVerdict :=
  if rechtsbehelfErhoben then
    (if abgabenOderKosten || polizeiUnaufschiebbar || gesetzlichVorgeschrieben
        || verkehrswegeMobilfunkDritte || sofortBesonders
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

end NormVM.Clusters.VwgoS80.Export
