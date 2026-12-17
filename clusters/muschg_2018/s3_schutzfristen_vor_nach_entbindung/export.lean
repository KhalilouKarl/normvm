import NormVM.DeonticCore

-- Public verified interface for the MuSchG § 3 Abs. 1 Satz 1 und 2 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.Muschg2018S3.Export

open NormVM.DeonticCore

def clusterId : String := "muschg_2018_s3_schutzfristen_vor_nach_entbindung"
def statutoryCitation : String := "MuSchG § 3 Abs. 1 Satz 1 und 2"

/-- Verdict from the elements, in the same order as manifest.json tatbestand.elements. -/
def evalVerdict (schwanger : Bool) (tageBisEntbindung : Int) (ausdruecklichBereit : Bool) :
    StatutoryVerdict :=
  if (schwanger && decide (tageBisEntbindung ≤ 42)) then
    (if !(ausdruecklichBereit) then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true 42 false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true 42 true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false 42 false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.Muschg2018S3.Export
