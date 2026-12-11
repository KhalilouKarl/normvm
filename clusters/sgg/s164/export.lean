import NormVM.DeonticCore

-- Public verified interface for the SGG § 164 Abs. 1 Satz 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS164.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s164"
def statutoryCitation : String := "SGG § 164 Abs. 1 Satz 1"

/-- Verdict from the four SGG § 164 Abs. 1 Satz 1 elements, in the same order as core.lean. -/
def evalVerdict (revisionEingelegt schriftlichEingelegt beiBundessozialgericht innerhalbEinesMonats : Bool) :
    StatutoryVerdict :=
  if revisionEingelegt then
    (if schriftlichEingelegt && beiBundessozialgericht && innerhalbEinesMonats
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true true false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true true true = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS164.Export
