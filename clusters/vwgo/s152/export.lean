import NormVM.DeonticCore

-- Public verified interface for the VwGO § 152 Abs. 1 cluster.
-- Research artifact. Provides no legal or tax advice. Self-contained restatement of core.lean.

namespace NormVM.Clusters.VwgoS152.Export

open NormVM.DeonticCore

def clusterId : String := "vwgo_s152"
def statutoryCitation : String := "VwGO § 152 Abs. 1"

/-- Verdict from the four § 152 Abs. 1 elements, in the same order as core.lean and manifest.json.
    Holds means the appeal exclusion applies. -/
def evalVerdict (ovgEntscheidung vorbehalt99Abs2 vorbehalt133Abs1 vorbehalt17aAbs4Satz4Gvg : Bool) :
    StatutoryVerdict :=
  if ovgEntscheidung then
    (if vorbehalt99Abs2 || vorbehalt133Abs1 || vorbehalt17aAbs4Satz4Gvg
     then StatutoryVerdict.negated else StatutoryVerdict.holds)
  else StatutoryVerdict.silent

theorem export_holds_witness :
    evalVerdict true false false false = StatutoryVerdict.holds := by
  decide

theorem export_negated_witness :
    evalVerdict true true false false = StatutoryVerdict.negated := by
  decide

theorem export_silent_witness :
    evalVerdict false false false false = StatutoryVerdict.silent := by
  decide

end NormVM.Clusters.VwgoS152.Export
