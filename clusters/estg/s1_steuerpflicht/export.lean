import NormVM.DeonticCore

-- Public verified interface for the EStG § 1 Abs. 4 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.EstgS1.Export

open NormVM.DeonticCore

def clusterId : String := "estg_s1_steuerpflicht"
def statutoryCitation : String := "EStG § 1 Abs. 4"

/-- Verdict from the three § 1 Abs. 4 elements, in the same order as core.lean. -/
def evalVerdict (inlaendische_einkuenfte kein_wohnsitz_aufenthalt_inland vorbehalt_nicht_greift : Bool) :
    StatutoryVerdict :=
  if inlaendische_einkuenfte then
    (if kein_wohnsitz_aufenthalt_inland && vorbehalt_nicht_greift
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true true = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.EstgS1.Export
