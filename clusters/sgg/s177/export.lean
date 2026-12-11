import NormVM.DeonticCore

-- Public verified interface for the SGG § 177 cluster (non-appealability of LSG decisions).
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.SggS177.Export

open NormVM.DeonticCore

def clusterId : String := "sgg_s177"
def statutoryCitation : String := "SGG § 177"

/-- Verdict from the four § 177 elements, in the same order as the manifest elements. -/
def evalVerdict (lsg_entscheidung beschwerde_an_bsg vorbehalt_160a_abs1 vorbehalt_17a_abs4_satz4_gvg : Bool) :
    StatutoryVerdict :=
  if lsg_entscheidung then
    (if beschwerde_an_bsg && !vorbehalt_160a_abs1 && !vorbehalt_17a_abs4_satz4_gvg
     then StatutoryVerdict.holds else StatutoryVerdict.negated)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true true false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true false false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false true false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.SggS177.Export
