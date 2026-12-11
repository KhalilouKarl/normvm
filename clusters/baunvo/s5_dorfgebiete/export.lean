import NormVM.DeonticCore

-- Public verified interface for the BauNVO § 5 Dorfgebiet cluster (Abs. 2 permitted-use list).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.BaunvoS5.Export

open NormVM.DeonticCore

def clusterId : String := "baunvo_s5_dorfgebiete"
def statutoryCitation : String := "BauNVO § 5 Abs. 2"

/-- Verdict from the five elements, in the same order as the manifest. -/
def evalVerdict (inDorfgebiet landforstBetrieb wohnenSonstiges gewerbeHandel gemeinbedarfAnlage : Bool) :
    StatutoryVerdict :=
  if inDorfgebiet then
    (if landforstBetrieb || wohnenSonstiges || gewerbeHandel || gemeinbedarfAnlage
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.BaunvoS5.Export
