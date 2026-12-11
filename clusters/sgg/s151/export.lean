import NormVM.DeonticCore

-- Public verified interface for the SGG § 151 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS151.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s151"
def statutoryCitation : String := "SGG § 151 Abs. 1"

/-- Verdict from the four § 151 Abs. 1 conditions, in the same order as the manifest elements. -/
def evalVerdict (berufungEingelegt beiLandessozialgericht innerhalbEinesMonats schriftlichOderProtokoll : Bool) :
    StatutoryVerdict :=
  if berufungEingelegt then
    (if beiLandessozialgericht && innerhalbEinesMonats && schriftlichOderProtokoll
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false true = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS151.Export
